package project.web.api;

import java.net.URLDecoder;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletRequest;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import kernel.exception.BusinessException;
import kernel.util.DateUtils;
import kernel.util.StringUtils;
import kernel.web.BaseAction;
import kernel.web.ResultObject;
import project.Constants;
import project.onlinechat.MessageUser;
import project.onlinechat.OnlineChatMessage;
import project.onlinechat.OnlineChatMessageService;
import project.onlinechat.OnlineChatVisitorMessageService;
import project.party.PartyService;
import project.party.model.Party;
import project.syspara.SysparaService;
import project.user.token.TokenService;

@RestController
@CrossOrigin
public class NewOnlineChatController extends BaseAction {

	private Logger logger = LoggerFactory.getLogger(NewOnlineChatController.class);
	
	@Resource
	private OnlineChatMessageService onlineChatMessageService;
	
	@Resource
	private OnlineChatVisitorMessageService onlineChatVisitorMessageService;
	
	@Resource
	private SysparaService sysparaService;
	
	@Resource
	private PartyService partyService;
	
	@Resource
	private TokenService tokenService;
	
	public final String action = "api/newOnlinechat";
	
	@RequestMapping(action + "!list.action")
	public Object list(HttpServletRequest request) {

		ResultObject resultObject = new ResultObject();
		try {
			String message_id = request.getParameter("message_id");
			String token = request.getParameter("token");
			String partyId = tokenService.cacheGet(token);
			partyId = StringUtils.isNullOrEmpty(partyId) ? this.getIp() : partyId;
			List<OnlineChatMessage> list = onlineChatMessageService.cacheGetList(message_id, 10, partyId, "user");
			// [2026-12-05] 客户首次进入会话页：自动发送一条问候语（仅新会话，已有消息不重复发）
			if (StringUtils.isNullOrEmpty(message_id) && list.isEmpty()) {
				try {
					String greeting = "Hello, welcome to Vexus online customer service. How can I help you?";
					if (partyId.indexOf(".") != -1 || partyId.indexOf(":") != -1) {
						onlineChatVisitorMessageService.saveSend(partyId, "text", "receive", greeting, "VEXUS_SYSTEM");
					} else {
						onlineChatMessageService.saveSend(partyId, "text", "receive", greeting, "VEXUS_SYSTEM");
					}
					list = onlineChatMessageService.cacheGetList(message_id, 10, partyId, "user");
				} catch (Exception ge) {
					logger.error("greeting error:", ge);
				}
			}
			// [2026-12-05] 用户端查看聊天时，标记客服消息为已读（已读回执）
			try {
				onlineChatMessageService.markRead(partyId);
			} catch (Exception e1) {
				logger.error("markRead error:", e1);
			}
			// 首页的时候才更新未读数
			if (StringUtils.isNullOrEmpty(message_id)) {
				MessageUser cacheMessageUser = onlineChatMessageService.cacheMessageUser(partyId);
				if (cacheMessageUser != null && cacheMessageUser.getUser_unreadmsg() > 0) {
					if (partyId.indexOf(".") != -1) {
						onlineChatVisitorMessageService.updateUnread(partyId, "user", "read");
					} else {
						onlineChatMessageService.updateUnread(partyId, "user", "read");
					}
				}
			}

			List<Map<String, Object>> data = new ArrayList<Map<String, Object>>();
			for (int i = 0; i < list.size(); i++) {
				Map<String, Object> map = new HashMap<String, Object>();
				map.put("id", list.get(i).getId().toString());
				map.put("send_receive", list.get(i).getSend_receive());
				String type = list.get(i).getType();
				map.put("type", type);
				String content = list.get(i).getContent();
				if ("img".equals(type)) {
					content = Constants.WEB_URL + "/public/showimg!showImg.action?imagePath=" + content;
				}
				map.put("content", content);
				map.put("createtime", DateUtils.format(list.get(i).getCreateTime(), "MM-dd HH:mm"));
				map.put("delete_status", list.get(i).getDelete_status());
				// [2026-12-05] 已读状态 / 引用回复
				map.put("read_status", list.get(i).getRead_status());
				map.put("quote_id", list.get(i).getQuote_id());
				map.put("quote_content", list.get(i).getQuote_content());
				data.add(map);
			}
			resultObject.setData(data);
		} catch (BusinessException e) {
			resultObject.setCode("1");
			resultObject.setMsg(e.getMessage());
		} catch (Exception e) {
			resultObject.setCode("1");
			resultObject.setMsg("Program error!");
			logger.error("error:", e);
		}
		return resultObject;
	}
	
	@RequestMapping(action + "!unread.action")
	public Object unread(HttpServletRequest request) {
		ResultObject resultObject = new ResultObject();
		try {
			int unreadMsg = 0;
			String token = request.getParameter("token");
			String partyId = tokenService.cacheGet(token);
			partyId = StringUtils.isNullOrEmpty(partyId) ? this.getIp() : partyId;
			unreadMsg = onlineChatMessageService.unreadMsg(partyId, "user", null);
			resultObject.setData(unreadMsg);
		} catch (BusinessException e) {
			resultObject.setCode("1");
			resultObject.setMsg(e.getMessage());
		} catch (Exception e) {
			resultObject.setCode("1");
			resultObject.setMsg("程序错误");
			logger.error("error:", e);
		}
		return resultObject;
	}
	
	/**
	 * [2026-12-05] 用户输入草稿上报（后台客服实时查看输入状态/草稿）
	 * text 为空表示清空草稿；peek=1 时只查询不写入（自测用）
	 */
	@RequestMapping(action + "!draft.action")
	public Object draft(HttpServletRequest request) {
		ResultObject resultObject = new ResultObject();
		try {
			String token = request.getParameter("token");
			String text = request.getParameter("text");
			String peek = request.getParameter("peek");
			String partyId = tokenService.cacheGet(token);
			partyId = StringUtils.isNullOrEmpty(partyId) ? this.getIp() : partyId;
			if (!StringUtils.isNullOrEmpty(text)) {
				text = URLDecoder.decode(text.replaceAll("%(?![0-9a-fA-F]{2})", "%25").replaceAll("\\+", "%2B"), "utf-8");
			}
			if (!"1".equals(peek)) {
				onlineChatMessageService.saveDraft(partyId, StringUtils.isNullOrEmpty(text) ? "" : text.trim());
			}
			resultObject.setData(onlineChatMessageService.getDraft(partyId));
		} catch (Exception e) {
			resultObject.setCode("1");
			resultObject.setMsg("程序错误");
			logger.error("draft error:", e);
		}
		return resultObject;
	}

	@RequestMapping(value = action + "!send.action")
	public Object send(HttpServletRequest request) {
		ResultObject resultObject = new ResultObject();
		try {
			String content = request.getParameter("content");
			String type = request.getParameter("type");
			// [2026-12-05] 草稿上报复用白名单接口：type=draft 时不发送消息，仅保存草稿（支持游客）
			if ("draft".equals(type)) {
				String draftText = content;
				if (!StringUtils.isNullOrEmpty(draftText)) {
					draftText = URLDecoder.decode(
							draftText.replaceAll("%(?![0-9a-fA-F]{2})", "%25").replaceAll("\\+", "%2B"), "utf-8");
				}
				String draftToken = request.getParameter("token");
				String draftPartyId = tokenService.cacheGet(draftToken);
				String draftKey = StringUtils.isNullOrEmpty(draftPartyId) ? this.getIp() : draftPartyId;
				onlineChatMessageService.saveDraft(draftKey, StringUtils.isNullOrEmpty(draftText) ? "" : draftText.trim());
				resultObject.setData(onlineChatMessageService.getDraft(draftKey));
				return resultObject;
			}
			String token = request.getParameter("token");
			if (StringUtils.isNullOrEmpty(content.trim()) || StringUtils.isNullOrEmpty(type)) {
				return resultObject;
			}
			content = URLDecoder.decode(content.replaceAll("%(?![0-9a-fA-F]{2})", "%25").replaceAll("\\+", "%2B"),"utf-8");
			// [2026-12-05] 引用回复参数
			String quote_id = request.getParameter("quote_id");
			String quote_content = request.getParameter("quote_content");
			if (!StringUtils.isNullOrEmpty(quote_content)) {
				try {
					quote_content = URLDecoder.decode(quote_content.replaceAll("%(?![0-9a-fA-F]{2})", "%25").replaceAll("\\+", "%2B"), "utf-8");
				} catch (Exception e1) {
					quote_content = null;
				}
			}
			if (StringUtils.isNullOrEmpty(quote_id)) {
				quote_id = null;
				quote_content = null;
			}			
			String loginPartyId = tokenService.cacheGet(token);
			if (StringUtils.isNullOrEmpty(loginPartyId)) {
				if (checkVisitorIp()) {
					return resultObject;
				}
				onlineChatVisitorMessageService.saveSend(this.getIp(), type, "send", content, null, quote_id, quote_content);
				// [2026-12-05] 发送后清空草稿
				try {
					onlineChatMessageService.saveDraft(this.getIp(), "");
				} catch (Exception e1) {
				}
				// [2026-12-05] 取消 AI 自动回复
			} else {
				if (checkUserBlack(loginPartyId)) {
					return resultObject;
				}
				onlineChatMessageService.saveSend(loginPartyId, type, "send", content, null, quote_id, quote_content);
				// [2026-12-05] 发送后清空草稿
				try {
					onlineChatMessageService.saveDraft(loginPartyId, "");
				} catch (Exception e1) {
				}
				// [2026-12-05] 取消 AI 自动回复
			}
		} catch (BusinessException e) {
			resultObject.setCode("1");
			resultObject.setMsg(e.getMessage());
		} catch (Exception e) {
			resultObject.setCode("1");
			resultObject.setMsg("程序错误");
			logger.error("error:", e);
		}
		return resultObject;
	}
	
	/**
	 * 检验游客ip是否是黑名单，true：是，false：否
	 */
	private boolean checkVisitorIp() {
		String blackMenu = sysparaService.find("online_visitor_black_ip_menu").getValue();
		List<String> list = new ArrayList<String>(Arrays.asList(blackMenu.split(",")));
		return list.contains(this.getIp());
	}

	private boolean checkUserBlack(String loginPartyId) {
		Party party = partyService.cachePartyBy(loginPartyId, true);
		String username = party.getUsername();
		String blackMenu = sysparaService.find("online_username_black_menu").getValue();
		List<String> list = new ArrayList<String>(Arrays.asList(blackMenu.split(",")));
		return list.contains(username);
	}
	
}
