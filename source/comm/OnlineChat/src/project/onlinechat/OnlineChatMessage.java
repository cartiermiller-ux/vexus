package project.onlinechat;

import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Table;

import kernel.bo.EntityObject;

/**
 * 客服留言表
 */
@Table(name="T_ONLINECHAT_MESSAGE")
public class OnlineChatMessage extends EntityObject implements Comparable<OnlineChatMessage> {
	
	@Column(name="PARTY_ID")
	private String partyId;
	
	/**
	 * send 发送 receive 接收
	 */
	@Column(name="SEND_RECEIVE")
	private String send_receive;// 1 用户发送 2 用户接收

	/**
	 * text img
	 */
	@Column(name="CONTENT_TYPE")
	private String type;

	@Column(name="CONTENT")
	private String content; //留言内容

	@Column(name="CREATE_TIME")
	private Date createTime;

	@Column(name="USERNAME")
	private String username; //用户名(管理员发送时纪录)

	private String target_username; //发送到指定用户

	@Column(name="IP")
	private String ip;
	
	/**
	 * 标记删除，-1:删除，0:正常
	 */
	@Column(name="DELETE_STATUS")
	private int delete_status=0;
	
	/**
	 * 已读状态：0 未读，1 已读（客服发出的消息被用户端读取后置 1）
	 */
	@Column(name="READ_STATUS")
	private int read_status = 0;

	/**
	 * 已读时间
	 */
	@Column(name="READ_TIME")
	private Date read_time;

	/**
	 * 引用的消息ID
	 */
	@Column(name="QUOTE_ID")
	private String quote_id;

	/**
	 * 引用的消息内容（冗余保存，便于两侧展示）
	 */
	@Column(name="QUOTE_CONTENT")
	private String quote_content;

	private static final long serialVersionUID = -4999012202564084751L;

	public String getPartyId() {
		return partyId;
	}

	public void setPartyId(String partyId) {
		this.partyId = partyId;
	}

	public String getSend_receive() {
		return send_receive;
	}

	public void setSend_receive(String send_receive) {
		this.send_receive = send_receive;
	}

	public String getType() {
		return type;
	}

	public void setType(String type) {
		this.type = type;
	}

	public String getContent() {
		return content;
	}

	public void setContent(String content) {
		this.content = content;
	}

	public Date getCreateTime() {
		return createTime;
	}

	public void setCreateTime(Date createTime) {
		this.createTime = createTime;
	}

	@Override
	public int compareTo(OnlineChatMessage onlineChatMessage) {
		if (this.createTime.after(onlineChatMessage.getCreateTime())) {
			return 1;
		} else if (this.createTime.before(onlineChatMessage.getCreateTime())) {
			return -1;
		}else {
			return 0;
		}
	}

	public String getUsername() {
		return username;
	}

	public void setUsername(String username) {
		this.username = username;
	}

	public String getIp() {
		return ip;
	}

	public void setIp(String ip) {
		this.ip = ip;
	}

	public String getTarget_username() {
		return target_username;
	}

	public void setTarget_username(String target_username) {
		this.target_username = target_username;
	}

	public int getDelete_status() {
		return delete_status;
	}

	public void setDelete_status(int delete_status) {
		this.delete_status = delete_status;
	}

	public int getRead_status() {
		return read_status;
	}

	public void setRead_status(int read_status) {
		this.read_status = read_status;
	}

	public Date getRead_time() {
		return read_time;
	}

	public void setRead_time(Date read_time) {
		this.read_time = read_time;
	}

	public String getQuote_id() {
		return quote_id;
	}

	public void setQuote_id(String quote_id) {
		this.quote_id = quote_id;
	}

	public String getQuote_content() {
		return quote_content;
	}

	public void setQuote_content(String quote_content) {
		this.quote_content = quote_content;
	}
}
