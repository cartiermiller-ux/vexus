<%@page language="java" pageEncoding="utf-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%!
	/* 兜底（仅在「直接访问」本 JSP 时生效，生产页面静态 include 时下面的判断会跳过，不会覆盖原值）：
	 * 本页设计为被 include/top.jsp 静态 include。生产路径中 basePath 已由 include/basePath.jsp
	 * 或 include/pagetop.jsp 声明并初始化；若直接访问 /admin/online_chat_new.jsp（顶层页面没有
	 * include 上述文件），这里用请求信息兜底计算 basePath，避免 include/head.jsp 等 Jasper 编译失败。 */
	private String basePath;
	/* 直接访问时的角色兜底：顶层页面未执行 top.jsp 的 <jsp:useBean id="security">，用该子类注入
	 * page 作用域 security bean，使页面片段能被渲染（仅静态 HTML/JS，接口仍需登录 token）。
	 * 生产页面不受影响（top.jsp 已设置 security page 属性，这里不会覆盖）。 */
	public static class VxChatStandaloneSecurity extends security.web.BaseSecurityAction {
		public boolean isRolesAccessible(String roles) { return true; }
	}
%>
<%
	if (basePath == null) {
		String vxProbeScheme = request.getHeader("X-Forwarded-Proto");
		if (vxProbeScheme == null || vxProbeScheme.trim().isEmpty()) { vxProbeScheme = request.getScheme(); }
		String vxProbeHost = request.getHeader("X-Forwarded-Host");
		if (vxProbeHost == null || vxProbeHost.trim().isEmpty()) { vxProbeHost = request.getServerName(); }
		String vxProbePort = request.getHeader("X-Forwarded-Port");
		if (vxProbePort == null) { vxProbePort = ""; }
		vxProbePort = vxProbePort.trim();
		String vxProbeHostPort = vxProbeHost;
		if (!vxProbePort.isEmpty()) {
			if (!"80".equals(vxProbePort) && !"443".equals(vxProbePort)) { vxProbeHostPort = vxProbeHost + ":" + vxProbePort; }
		} else {
			int vxProbeServerPort = request.getServerPort();
			if (vxProbeServerPort != 80 && vxProbeServerPort != 443) { vxProbeHostPort = vxProbeHost + ":" + vxProbeServerPort; }
		}
		basePath = vxProbeScheme.trim() + "://" + vxProbeHostPort + request.getContextPath() + "/";
	}
%>
<%
	/* 仅当本 JSP 作为「顶层请求页面」被直接访问时才补 security bean（生产路径由 top.jsp 提供）。 */
	String vxProbeServletPath = request.getServletPath();
	boolean vxProbeStandalone = (vxProbeServletPath != null && vxProbeServletPath.endsWith("/online_chat_new.jsp"));
	if (vxProbeStandalone && pageContext.getAttribute("security") == null) {
		try {
			pageContext.setAttribute("security", new VxChatStandaloneSecurity());
		} catch (Throwable vxSecurityIgnored) { }
	}
%>


<!DOCTYPE html>
<html>
<head>
<%@ include file="include/head.jsp"%>
<!-- ========== Css Files ========== -->
		<link href="css/root.css" rel="stylesheet">
		<style>
			.panel-body-chat .mailbox-inbox .searchbutton {
			  right: 22px;
				top: 23px;
				padding-left: 10px;
				padding-right: 10px;
				cursor: pointer;
				line-height: 32px;
				border-radius: 0 999px 999px 0;
			}
			.panel-body-chat .mailbox-inbox .searchbutton:after{
				content: '';
				position: absolute;
				top: 5px;
				bottom: 5px;
				left: 0;
				width: 1px;
				background-color: rgba(0, 0, 0, 0.5);
			}
			.panel-body-chat .mailbox-inbox .searchbutton:hover i{
				color: rgba(0, 0, 0, 0.9);
			}
			.panel-body-chat .bigImg{overflow: auto;display: none;text-align: center;position: fixed;top: 40px;bottom: 0;left: 0;width: 100%;background-color: rgba(0,0,0,0.4);z-index: 1000;}
			.panel-body-chat .bigImg img{width: 300px;margin-top: 30px;}
			.panel-body-chat .unreadhide{display: none;}
			.panel-body-chat .chat .conv .img{width: 40px;height: 40px;}
			.panel-body-chat .item-li-on{background: #D5EAFF;}
			.panel-body-chat .chat .conv{height: calc( 100% - 223px);overflow: auto;color: black;}
			.conv-loading{position:fixed;top: 175px;left:25%;right: 0;height: 100%;text-align: center;}
			.conv-loading img{width: 50px;margin-top: 100px;}
			.panel-body-chat .chat .conv .ballon {
			    max-width: 80%;
			    word-break: break-all;
					margin: 5px 0;
					padding: 4px 20px;
					white-space: pre-line;
			}
			.panel-body-chat .chat .conv .date{border:0;padding: 0;}
			.panel-body-chat .chat .conv li{margin: 0;}
			.panel-body-chat .container-mailbox{
/* 				width: 1000px; */
				height: 100%;
				margin: 0 auto;
				background-color: #fff;
				overflow: hidden;
			}
			.panel-body-chat .mailbox-inbox .unread {
			    position: absolute;
			    font-size: 10px;
			    right: 20px;
			    bottom: 20px;
			    color: #fff;
					background-color: #f00;
					width: 20px;
					height: 20px;
					line-height: 20px;
					text-align: center;
					border-radius: 30px;
			}
			.panel-body-chat .fixed-right-b{
				position: fixed;
				right: 60px;
				bottom: 180px;
				width: 50px;
				height: 50px;
				line-height: 50px;
				background-color: #fff;
				border-radius: 50px;
				box-shadow: 0 0 10px rgba(0,0,0,0.5);
				text-align: center;
				color: #999;
				cursor: pointer;
			}
			.panel-body-chat .fixed-right-b i{
				font-size: 50px;
				font-weight: 600;
			}
			.panel-body-chat .un-num{
				position: absolute;
				top: -20px;
				left: 10px;
				width: 30px;
				height: 30px;
				line-height: 30px;
				border-radius: 30px;
				text-align: center;
				background-color: #0066ff;
				color: #fff;
				font-size: 16px;
				font-weight: 600;
			}
			.panel-body-chat .title h1{line-height: 55px;}
			.panel-body-chat .img-show{width: 260px;cursor: pointer;}
			.panel-body-chat .img-loading{width: 100px;}
			.panel-body-chat .msg-list{width: 100%;height: calc( 100% - 85px);overflow: auto;}
			.panel-body-chat .right-msg{text-align: right; padding-right: 70px; padding-left: 0px!important;color:black}
			.panel-body-chat .right-msg .img{right:0;left: unset!important;}
			.panel-body-chat .mailbox .write{padding: 0 20px;}
			.panel-body-chat .mailbox,.panel-body-chat .padding-0,.panel-body-chat .mailbox-inbox{height: 100%;}
			/*滚动条样式*/
			.panel-body-chat .conv::-webkit-scrollbar {width: 4px;}
			.panel-body-chat .conv::-webkit-scrollbar-thumb {
					border-radius: 10px;
					-webkit-box-shadow: inset 0 0 5px rgba(0,0,0,0.2);
					background: rgba(0,0,0,0.2);
			}
			.panel-body-chat .conv::-webkit-scrollbar-track {
					-webkit-box-shadow: inset 0 0 5px rgba(0,0,0,0.2);
					border-radius: 0;
					background: rgba(0,0,0,0.1);

			}
			.panel-body-chat .msg-list::-webkit-scrollbar {width: 4px;}
			.panel-body-chat .msg-list::-webkit-scrollbar-thumb {
					border-radius: 10px;
					-webkit-box-shadow: inset 0 0 5px rgba(0,0,0,0.2);
					background: rgba(0,0,0,0.2);
			}
			.panel-body-chat .msg-list::-webkit-scrollbar-track {
					-webkit-box-shadow: inset 0 0 5px rgba(0,0,0,0.2);
					border-radius: 0;
					background: rgba(0,0,0,0.1);

			}
			.write{position: relative;}
			.photo-add {
				position: absolute;
				right: 30px;
				top: 5px;
				width: 30px;
				height: 30px;
				cursor: pointer;
			}
			
			.item-image {
			    display: block;
			    width: 100%;
			    /* height: 100%; */
			}
			
			.uploader-file {
			    opacity: 0;
			    position: absolute;
			    top: 0;
			    left: 0;
			    width: 100%;
			    height: 100%;
			    cursor: pointer;
			    z-index:-1;
			}
			.panel-body-chat .remarks{
				color: #76747a;
				font-size: 10px;
				margin-left: 3px;
			}
			.chat .title{padding: 12px 20px 0;}
		    .panel-body-chat .chat .title h1{display: inline-block;line-height: 25px;}
		    .panel-body-chat .title-bz{
		        color: #0066FF;
		        font-size: 12px;
		        text-decoration: underline;
		        margin-left: 2px;
		        cursor: pointer;
		    }
		    .panel-body-chat .user-bz{
                color:black;
		        display: none;
		        border: 1px solid #ccc;
		        font-size: 12px;
		        height: 24px;
		        border-radius: 5px;
		    }
		    .panel-body-chat .user-detail{display: inline-block;}
 		    .panel-body-chat .user-detail>span{margin-left: 30px; color:black}
		    .panel-body-chat .user-detail .label{font-size: 13px;}
		    .panel-body-chat .user-detail-time>span{margin-right: 30px; color:black}
		    #unsend-btn{filter: grayscale(80%);cursor: not-allowed;}
		    .ballon{position: relative;}
		    .msg-img{
		    	display: inline-block;
			    position: absolute;
			    top: 5px;
			    left: -24px;
			    width: 20px;
			    height: 20px;
			    background:url("<%=basePath%>img/chat/loading.gif");
			    background-size: 100% 100%;
			}
			.msg-img-null{
			    background:url("<%=basePath%>img/chat/gth.png");
			    background-size: 100% 100%;
			}
			.bot-list-loading{text-align: center;padding: 0 0 10px 0;font-size: 12px;color: #666;}
			.bot-list-loading img{width: 20px;margin: 0 10px 0 0;}
			.login_status-success{
				background-color: #26a65b;
				padding: 1px 6px;
			    font-weight: 600;
			    border-radius: 4px;
			    color: #ffffff;
			}
			.right-msg{position: relative;}
			.msg-back{
				cursor: pointer;
				position: absolute;
				top: 0px;
			    right: 46px;
 			    background-color: #ffffff;
			    padding: 6px;
			    box-shadow: 0px 0px 3px 0 #333333;
			    z-index: 10;
			}
			.right-msg.color-gray{position: relative;}
			.right-msg.color-gray p{background-color: #cdcbcb!important;}
			.right-msg.color-gray img:nth-last-child(1){filter: grayscale(1);margin: 5px 0;}
			.right-msg.color-gray:before{
				content: "↶";
				font-size: 16px;
    			position: absolute;
    			right: 74px;
    			top: -12px;
			}
		</style>

<style>
/* 为快捷语栏与发送按钮预留空间：原页面 .conv 仅预留 223px，会挤压发送区（发送/清空按钮被裁切） */
.panel-body-chat .chat .conv{height:calc(100% - 270px)}
/* ===================== 快捷回复 Quick Reply ===================== */
#vx-quick-reply-bar{position:relative;display:flex;align-items:center;gap:8px;padding:7px 12px;background:#f7f8fa;border-top:1px solid #e6e8eb;box-sizing:border-box;min-height:40px;color:#33383f;flex-wrap:nowrap}
#vx-quick-reply-list{display:flex;align-items:center;gap:6px;flex:1 1 auto;min-width:0;overflow-x:auto;overflow-y:hidden;padding:2px 0;scrollbar-width:thin}
#vx-quick-reply-list::-webkit-scrollbar{height:4px}
#vx-quick-reply-list::-webkit-scrollbar-thumb{background:rgba(0,0,0,.18);border-radius:2px}
#vx-quick-reply-list::-webkit-scrollbar-track{background:transparent}
.vx-qr-chip{flex:0 0 auto;max-width:230px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;border:1px solid #d8dde3;background:#fff;color:#3a4048;border-radius:15px;padding:4px 12px;font-size:12px;line-height:18px;cursor:pointer;transition:border-color .15s,color .15s,background .15s;outline:none}
.vx-qr-chip:hover{border-color:#1890ff;color:#1890ff;background:#f2f8ff}
.vx-qr-chip:active{background:#e6f2ff}
.vx-qr-chip.vx-qr-busy{color:#96a0ab;border-style:dashed;cursor:default;background:#fbfcfd}
.vx-qr-chip.vx-qr-flash{animation:vxQrFlash 1.1s ease-out}
@keyframes vxQrFlash{0%{background:#d8ecff;border-color:#1890ff;color:#0f7ae5}100%{background:#fff;border-color:#d8dde3;color:#3a4048}}
.vx-qr-empty{flex:0 0 auto;color:#9aa4af;font-size:12px;padding:0 2px;white-space:nowrap}
#vx-quick-reply-tools{display:flex;align-items:center;gap:6px;flex:0 0 auto}
.vx-qr-tool{display:inline-flex;align-items:center;justify-content:center;border:1px solid #d8dde3;background:#fff;color:#4a5561;border-radius:15px;padding:4px 11px;font-size:12px;line-height:18px;cursor:pointer;transition:border-color .15s,color .15s,background .15s;outline:none;white-space:nowrap}
.vx-qr-tool:hover{border-color:#1890ff;color:#1890ff;background:#f2f8ff}
#vx-quick-reply-tools .vx-qr-tool-primary{border-color:#1890ff;color:#1890ff;background:#f2f8ff}
#vx-quick-reply-tools .vx-qr-tool-primary:hover{background:#1890ff;color:#fff}
#vx-quick-reply-composer{display:none;position:absolute;left:12px;right:12px;bottom:calc(100% + 8px);z-index:60;background:#fff;border:1px solid #e0e5ea;border-radius:10px;box-shadow:0 12px 32px rgba(16,24,40,.16);padding:12px 14px;box-sizing:border-box;color:#33383f;text-align:left}
#vx-quick-reply-composer.vx-open{display:block}
#vx-quick-reply-composer .vx-qr-composer-label{display:block;font-size:12px;color:#6b7683;margin:0 0 8px;line-height:1.4}
#vx-quick-reply-composer .vx-qr-composer-row{display:flex;align-items:center;gap:8px}
#vx-quick-reply-composer input{flex:1 1 auto;min-width:0;height:34px;border:1px solid #d8dde3;border-radius:8px;padding:0 12px;font-size:13px;color:#24292f;background:#fff;outline:none;box-sizing:border-box}
#vx-quick-reply-composer input:focus{border-color:#1890ff;box-shadow:0 0 0 3px rgba(24,144,255,.12)}
#vx-quick-reply-composer input::placeholder{color:#a6b0ba}
.vx-qr-btn{display:inline-flex;align-items:center;justify-content:center;height:34px;padding:0 16px;border-radius:8px;font-size:13px;cursor:pointer;border:1px solid #d8dde3;background:#fff;color:#4a5561;box-sizing:border-box;outline:none;transition:border-color .15s,color .15s,background .15s;white-space:nowrap}
.vx-qr-btn:hover{border-color:#1890ff;color:#1890ff}
.vx-qr-btn.vx-qr-btn-primary{background:#1890ff;border-color:#1890ff;color:#fff}
.vx-qr-btn.vx-qr-btn-primary:hover{background:#0f7ae5;border-color:#0f7ae5;color:#fff}
.vx-qr-btn.vx-qr-btn-sm{height:28px;padding:0 10px;font-size:12px;border-radius:6px}
#vx-quick-reply-modal{position:fixed;inset:0;z-index:99998;background:rgba(16,24,40,.5);display:none;align-items:center;justify-content:center;padding:24px;box-sizing:border-box}
#vx-quick-reply-modal.vx-open{display:flex}
#vx-quick-reply-card{width:600px;max-width:94vw;max-height:82vh;background:#fff;color:#24292f;border-radius:12px;box-shadow:0 24px 70px rgba(16,24,40,.35);display:flex;flex-direction:column;overflow:hidden;font-size:13px;line-height:1.6;font-family:inherit;text-align:left}
.vx-qr-head{display:flex;align-items:flex-start;justify-content:space-between;gap:12px;padding:18px 20px 0;flex:0 0 auto}
.vx-qr-head h4{margin:0;padding:0;font-size:16px;font-weight:600;color:#1f2937;line-height:1.4;border:0}
.vx-qr-head p{margin:4px 0 0;padding:0;font-size:12px;color:#7a8794;line-height:1.5}
.vx-qr-close{flex:0 0 auto;width:30px;height:30px;border:0;background:transparent;color:#8a95a1;font-size:20px;line-height:1;border-radius:8px;cursor:pointer;padding:0;margin:-4px -4px 0 0;outline:none}
.vx-qr-close:hover{background:#f2f4f7;color:#4a5561}
.vx-qr-add{flex:0 0 auto;display:flex;align-items:center;gap:8px;margin:14px 20px 0;padding:10px;background:#f7f9fb;border:1px solid #e8edf2;border-radius:10px}
.vx-qr-add input{flex:1 1 auto;min-width:0;height:36px;border:1px solid #d8dde3;border-radius:8px;padding:0 12px;font-size:13px;color:#24292f;background:#fff;outline:none;box-sizing:border-box}
.vx-qr-add input:focus{border-color:#1890ff;box-shadow:0 0 0 3px rgba(24,144,255,.12)}
.vx-qr-add input::placeholder{color:#a6b0ba}
.vx-qr-add .vx-qr-btn{height:36px;padding:0 18px}
.vx-qr-listwrap{flex:1 1 auto;min-height:140px;max-height:44vh;overflow-y:auto;margin:12px 20px 0;border:1px solid #e8edf2;border-radius:10px;background:#fff}
.vx-qr-listwrap::-webkit-scrollbar{width:6px}
.vx-qr-listwrap::-webkit-scrollbar-thumb{background:rgba(0,0,0,.16);border-radius:3px}
.vx-qr-listwrap::-webkit-scrollbar-track{background:transparent}
.vx-qr-item{display:flex;align-items:flex-start;gap:10px;padding:11px 12px;border-bottom:1px solid #eef1f4;box-sizing:border-box}
.vx-qr-item:last-child{border-bottom:0}
.vx-qr-item:hover{background:#fafbfc}
.vx-qr-item .vx-qr-num{flex:0 0 auto;width:22px;height:22px;line-height:22px;text-align:center;border-radius:11px;background:#eef4fb;color:#5b6b7c;font-size:11px;margin-top:1px}
.vx-qr-item .vx-qr-text{flex:1 1 auto;min-width:0;color:#24292f;font-size:13px;line-height:1.6;word-break:break-all;white-space:pre-wrap}
.vx-qr-item .vx-qr-item-actions{flex:0 0 auto;display:flex;gap:4px;opacity:0;transition:opacity .12s}
.vx-qr-item:hover .vx-qr-item-actions,.vx-qr-item.vx-editing .vx-qr-item-actions{opacity:1}
.vx-qr-mini{border:0;background:transparent;color:#5b6b7c;font-size:12px;line-height:20px;padding:3px 7px;border-radius:6px;cursor:pointer;outline:none;white-space:nowrap}
.vx-qr-mini:hover{background:#eef4fb;color:#1890ff}
.vx-qr-mini.vx-danger:hover{background:#fdecec;color:#e5484d}
.vx-qr-empty-list{padding:40px 20px;text-align:center;color:#9aa4af;font-size:13px}
.vx-qr-editrow{display:flex;align-items:center;gap:8px;flex:1 1 auto;min-width:0}
.vx-qr-editrow input{flex:1 1 auto;min-width:0;height:32px;border:1px solid #1890ff;border-radius:7px;padding:0 10px;font-size:13px;color:#24292f;background:#fff;outline:none;box-sizing:border-box;box-shadow:0 0 0 3px rgba(24,144,255,.12)}
.vx-qr-foot{flex:0 0 auto;display:flex;align-items:center;justify-content:space-between;gap:12px;padding:12px 20px 16px}
.vx-qr-tip{flex:1 1 auto;min-width:0;margin:0;padding:0;font-size:11px;color:#98a2ae;line-height:1.5}
.vx-qr-foot-actions{display:flex;gap:8px;flex:0 0 auto}
#vx-quick-reply-reset.vx-armed{background:#fdecec;border-color:#f3b0b2;color:#e5484d}
#vx-quick-reply-toast{position:fixed;left:50%;bottom:32px;transform:translateX(-50%) translateY(10px);z-index:1000000;background:#2b3440;color:#fff;border-radius:8px;padding:9px 14px;font-size:13px;line-height:1.5;box-shadow:0 10px 30px rgba(0,0,0,.25);display:none;align-items:center;gap:10px;max-width:80vw;box-sizing:border-box}
#vx-quick-reply-toast.vx-open{display:flex;animation:vxQrToastIn .18s ease-out}
#vx-quick-reply-toast .vx-qr-toast-undo{border:0;background:transparent;color:#7fc4ff;font-size:13px;cursor:pointer;padding:0;text-decoration:underline;outline:none;white-space:nowrap}
@keyframes vxQrToastIn{from{opacity:0;transform:translateX(-50%) translateY(16px)}to{opacity:1;transform:translateX(-50%) translateY(0)}}

/* ===================== 会话增强：已读状态 / 引用回复 / 撤回 ===================== */
#vx-quote-bar{display:none;align-items:center;gap:8px;margin:0 20px 6px;padding:6px 10px;background:#f0f7ff;border:1px solid #b9d9ff;border-left:3px solid #1890ff;border-radius:6px;font-size:12px;color:#3a4048;box-sizing:border-box}
#vx-quote-bar.vx-on{display:flex}
#vx-quote-bar .vx-quote-bar-label{color:#1890ff;font-weight:600;flex:0 0 auto}
#vx-quote-bar .vx-quote-bar-text{flex:1 1 auto;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;color:#6b7280}
#vx-quote-bar .vx-quote-bar-close{flex:0 0 auto;border:0;background:transparent;color:#96a0ab;font-size:16px;line-height:1;cursor:pointer;padding:2px 4px;border-radius:4px;outline:none}
#vx-quote-bar .vx-quote-bar-close:hover{background:#e6f2ff;color:#1890ff}
.vx-quote-block{display:block;margin:0 0 4px;padding:2px 8px;border-left:3px solid #a9bccf;background:#f3f4f6;border-radius:3px;color:#6b7280;font-size:12px;line-height:17px;text-align:left;word-break:break-all;max-height:40px;overflow:hidden;white-space:normal;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical}
.vx-quote-outside{margin:0 0 4px auto;max-width:80%;padding:2px 8px;border-left:3px solid #a9bccf;background:#f3f4f6;border-radius:3px;color:#6b7280;font-size:12px;line-height:17px;text-align:left;word-break:break-all;max-height:40px;overflow:hidden;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical}
.vx-msg-row{position:relative}
.vx-msg-actions{position:absolute;top:-9px;right:46px;display:none;z-index:12;background:#fff;border:1px solid #e2e6ea;border-radius:5px;box-shadow:0 2px 8px rgba(0,0,0,.14);padding:1px;white-space:nowrap}
.vx-msg-row.vx-msg-other .vx-msg-actions{right:auto;left:46px}
.vx-msg-row:hover .vx-msg-actions{display:inline-flex}
.vx-msg-act{display:inline-block;border:0;background:transparent;color:#4a5561;border-radius:4px;padding:2px 8px;font-size:12px;line-height:18px;cursor:pointer;outline:none}
.vx-msg-act:hover{background:#f2f8ff;color:#1890ff}
.vx-msg-act-recall:hover{background:#fdecec;color:#e5484d}
.vx-read-tag{display:inline-block;margin:0 0 2px;padding:0 5px;font-size:11px;line-height:16px;border-radius:3px;border:1px solid transparent;vertical-align:middle}
.vx-read-no{color:#8a919c;background:#f2f3f5;border-color:#e5e7eb}
.vx-read-yes{color:#0a7d32;background:#e8f7ee;border-color:#b7e4c7}
.vx-recalled-tag{display:inline-block;margin:0 0 2px;padding:0 5px;font-size:11px;line-height:16px;border-radius:3px;color:#8a919c;background:#f2f3f5;border:1px solid #e5e7eb;vertical-align:middle}
.vx-msg-row.vx-msg-other .vx-read-tag,.vx-msg-row.vx-msg-other .vx-recalled-tag{display:none}

</style>
</head>
<body>
	<%@ include file="include/loading.jsp"%>
	<input type="hidden" value="" id="partyid" />
		<input type="hidden" value="1" id="pageno" />
		<input type="hidden" value="" id="message_id" />
		
		<input type="hidden" value="1" id="isScroll" /><!-- 是否滚动底部 0到底/1没到底 -->
		<input type="hidden" value="1" id="hasmore" /><!-- 是否有上一页 0无/1有 -->
		<input type="hidden" id="chat_token"/>
		<!-- Start Page Loading -->
		<div class="loading"><img src="<%=basePath%>img/chat/loading.gif" alt="loading-img"></div>
		<!-- End Page Loading -->
		
		<!-- Start Page BigImg -->
		<div class="bigImg"><img src="" alt="img"></div>
		<!-- End Page BigImg -->


		<!-- Start Mailbox -->
		<div class="mailbox clearfix">



			<!-- Start Mailbox Container -->
			<div class="container-mailbox">

				<!-- Start Mailbox Inbox -->
				<div class="col-md-3 col-sm-3 col-xs-3 padding-0">
					<ul class="mailbox-inbox">

						<li class="search">
							<form>
								<input type="text" class="mailbox-search" id="mailboxsearch" placeholder="Search">
								<span onclick="searchMsg()" class="searchbutton"><i class="fa fa-search"></i></span>
							</form>
							<div style="margin: 3px 0 0 10px;color:#f88282;">搜索成功后将接手该用户</div>
						</li>
						<!-- 消息列表 -->
						<div class="msg-list">

						</div>


					</ul>
				</div>
				<!-- End Mailbox Inbox -->

				<!-- Start Chat -->
				<div class="chat col-md-9 col-sm-9 col-xs-9 padding-0">

					<!-- Start Title -->
					<div class="title">
						<h1></h1>
						<small class="t_bz" style="color:black">(这是备注)</small>
			            <span onclick="openBz()" class="title-bz">设置备注</span>
			            <input onblur="setBz()" onKeyPress="if(window.event.keyCode==13) this.blur()" type="text" maxlength="50" value="" placeholder="请输入备注" class="user-bz" />
			            <div class="user-detail">
			              <span>UID：<span class="usercode"></span></span>
			              <span>账户类型：<span class="role_name"></span></span>
			              <span>推荐人：<span class="recom_parent_name"></span></span>
			              <span>登录IP：<span class="login_ip"></span></span>
			            </div>
			            <div class="user-detail-time">
			              <span>注册时间：<span class="create_time"></span></span>
			              <span>最后登录时间：<span class="last_login_time"></span></span>
			            </div>
						<div class="btn-group" role="group" aria-label="..." style="right:40px;color:black">
							<button onclick="deleteUser()" type="button" class="btn btn-icon btn-sm btn-light"><i class="fa fa-trash "></i></button>
						</div>
					</div>
					<!-- End Title -->

					<!-- Start Conv -->
					<div class="conv-loading"><img src="<%=basePath%>img/chat/loading.gif" alt="loading-img"></div>
					<ul class="conv" id="conv-all">

					</ul>
					<div class="bot-list-loading"><img src="<%=basePath%>img/chat/loading.gif" alt="loading-img">加载中...</div>
					<!-- End Conv -->


					<div id="vx-quick-reply-bar">
						<div id="vx-quick-reply-list"></div>
						<div id="vx-quick-reply-tools">
							<button type="button" class="vx-qr-tool vx-qr-tool-primary" id="vx-quick-reply-add-toggle" title="新增快捷回复">＋ 添加</button>
							<button type="button" class="vx-qr-tool" id="vx-quick-reply-edit" title="管理快捷回复">快捷回复设置</button>
						</div>
						<div id="vx-quick-reply-composer">
							<span class="vx-qr-composer-label">新增快捷回复（中文 + English，保存后显示在输入框上方）</span>
							<div class="vx-qr-composer-row">
								<input type="text" id="vx-quick-reply-composer-input" maxlength="200" placeholder="中文内容（必填）">
								<input type="text" id="vx-quick-reply-composer-input-en" maxlength="300" placeholder="English content（必填）">
								<button type="button" class="vx-qr-btn vx-qr-btn-primary" id="vx-quick-reply-composer-save">保存</button>
								<button type="button" class="vx-qr-btn" id="vx-quick-reply-composer-cancel">取消</button>
							</div>
						</div>
					</div>
										<div id="vx-typing-bar" aria-live="polite">
						<span class="vx-typing-label">对方正在输入<span class="vx-typing-dots"><i>.</i><i>.</i><i>.</i></span></span>
						<span class="vx-typing-draft"></span>
					</div>
					<div id="vx-quote-bar" aria-live="polite">
						<span class="vx-quote-bar-label">引用：</span><span class="vx-quote-bar-text"></span>
						<button type="button" class="vx-quote-bar-close" id="vx-quote-cancel" title="取消引用" aria-label="取消引用">×</button>
					</div>

					<div class="write">
						<div class="photo-add">
							<img class="item-image" src="<%=basePath%>img/chat/icon-add-old.png" alt="">
					
							<input type="file" accept="image/*"
									name="uploader-input" 
									class="uploader-file"
									id="upload">
						</div>
						<div class="">
							<p><textarea id="send-textarea" class="textarea form-control" placeholder="Enter 发送，Shift+Enter 换行"
								 style="height:100px; width:100%;"></textarea></p>
<!-- 							<p>	 			  -->
<!--                       <input id="send-textarea" name="money_revise" class="textarea form-control" -->
<!--                              placeholder="Enter 发送，Shift+Enter 换行" style="height:100px; width:100%;"/> -->
<!-- 								 </p> -->

							<button id="send-btn" onclick="sendMsg('text')" style="float: right;" class="btn btn-default margin-l-5">发送</button>
							<button id="unsend-btn" style="float: right;" class="btn btn-default margin-l-5">发送</button>
							<button onclick="clearSendWord()" style="float: right;" type="reset" class="btn">清空</button>
						</div>
					</div>


				</div>
				<!-- End Chat -->

			</div>
			<!-- End Mailbox Container -->

		</div>
		<!-- End Mailbox -->


		<div class="fixed-right-b" onclick="goBottom()">
			<div class="un-num">0</div>
			<i class="fa fa-angle-down"></i>
		</div>
		<script type="text/javascript" src="<%=basePath%>js/jquery.min.js"></script>

<c:if test="${security.isRolesAccessible('ROLE_ROOT,ROLE_ADMIN,ROLE_CUSTOMER')}">

		<script>
			function userInfo(id){
				$('#modal_chat_user_info').modal("show");	
			}
		
		</script>
		<script>
			function htmlEncodeJQ ( str ) {
			  return $('<span/>').text( str ).html();
			}
			
			
			var chatHeight = $(".conv").height() + 40;
			$(window).resize(function() {
				chatHeight = $(".conv").height() + 40;
			});
			var setInt = null;//定时器
			// 用户列表
			function getMsgList(partyid) {
				$.ajax({
					type: 'GET',
					data: {token:$("#chat_token").val()
					},
					url: "<%=basePath%>public/newAdminOnlineChatAction!userlist.action",
					success: function(data) {
						var res = $.parseJSON(data);
						if (res.code == 0) {
							var msgList = res.data;
							var msgContent = '';
							if(msgList.length>0){
								if($("#pageno").val()==1){
									if(!$(".title h1").html()){
										$(".title h1").html(msgList[0].username);
									}
									if(!$("#partyid").val()){
										$("#partyid").val(msgList[0].partyid);
										getMsgDetailList(msgList[0].partyid,false);
										getMsgDetailList(msgList[0].partyid,true);
									}
								}
							}else{
								$(".title h1").html('');
								$(".mailbox-inbox .msg-list").html('');
								$(".conv").html('');
								$("#partyid").val("");
								$(".conv-loading").hide();
								clearChatList();
								return
							}

							// 获取用户详细信息
							if(!$(".usercode").html()){
								getUserInfo();
							}
							
							
							
							var liLen = $(".mailbox-inbox .msg-list li").length;
							if(liLen==0){
								for (var i = 0; i < msgList.length; i++) {
									var remarks='';
									if(msgList[i].remarks){
										remarks = '('+msgList[i].remarks+')'
									}
									msgContent += '<li class="item-li '
										+ msgList[i].username +'" partyid="'
										+ msgList[i].partyid +'"><a href="#" class="item clearfix"><img src="'
										+'<%=basePath%>img/chat/my-ico2.png' + '" alt="img" class="img"><span class="from"><span class="fromname">'
										+ msgList[i].username + '</span><span class="remarks">'
										+ remarks +'</span></span><span class="chat_content">'
										+ htmlEncodeJQ(msgList[i].content) + '</span><span class="date">'
										+ msgList[i].updatetime + '</span>';
									if(msgList[i].unreadmsg){
										msgContent += '<span class="unread">'
										+ msgList[i].unreadmsg + '</span>'
										
										//有未读消息时刷新列表
										if(msgList[i].partyid == $("#partyid").val()&&$("#isScroll").val()==0){
											getMsgDetailList($("#partyid").val(),false)
											getMsgDetailList($("#partyid").val(),true)
										}
									}else{
										msgContent += '<span class="unread unreadhide">'
										+ msgList[i].unreadmsg + '</span>';
									}
									msgContent += '</a></li>'
								}
								$(".mailbox-inbox .msg-list").html(msgContent);
							}else{
								var tiLi = '';
								var jianNum = Math.abs(liLen - msgList.length);
								for (var i = 0; i < jianNum; i++){
									if(msgList.length<liLen){
										//减
										$(".mailbox-inbox .msg-list li:last-child").remove();
									}else{
										//加
										var remarks='';
										if(msgList[i].remarks){
											remarks = '('+msgList[i].remarks+')'
										}
										var msgContent = '<li class="item-li '
											+ msgList[i].username +'" partyid="'
											+ msgList[i].partyid +'"><a href="#" class="item clearfix"><img src="'
											+'<%=basePath%>img/chat/my-ico2.png' + '" alt="img" class="img"><span class="from"><span class="fromname">'
											+ msgList[i].username + '</span><span class="remarks">'
											+ remarks +'</span></span><span class="chat_content">'
											+ htmlEncodeJQ(msgList[i].content) + '</span><span class="date">'
											+ msgList[i].updatetime + '</span>';
										if(msgList[i].unreadmsg){
											msgContent += '<span class="unread">'
											+ msgList[i].unreadmsg + '</span>';

											//有未读消息时刷新列表
											if(msgList[i].partyid == $("#partyid").val()&&$("#isScroll").val()==0){
												getMsgDetailList($("#partyid").val(),false)
												getMsgDetailList($("#partyid").val(),true)
											}
										}else{
											msgContent += '<span class="unread unreadhide">'
											+ msgList[i].unreadmsg + '</span>';
										}
										msgContent += '</a></li>'
										$(".mailbox-inbox .msg-list").append(msgContent);
									}
								}
								for (var i = 0; i < msgList.length; i++) {
									if(msgList[i].unreadmsg){
										$(".mailbox-inbox .msg-list li").eq(i).find(".unread").html(msgList[i].unreadmsg);
										$(".mailbox-inbox .msg-list li").eq(i).find(".unread").removeClass("unreadhide");

										
										//有未读消息时刷新列表
										if(msgList[i].partyid == $("#partyid").val()&&$("#isScroll").val()==0){
											getMsgDetailList($("#partyid").val(),false)
											getMsgDetailList($("#partyid").val(),true)
										}
									}else{
										$(".mailbox-inbox .msg-list li").eq(i).find(".unread").addClass("unreadhide");
										$(".mailbox-inbox .msg-list li").eq(i).find(".unread").html(0);
									}
									$(".mailbox-inbox .msg-list li").eq(i).find(".fromname").html(msgList[i].username);
									var remarks='';
									if(msgList[i].remarks){
										remarks = '('+msgList[i].remarks+')'
									}
									$(".mailbox-inbox .msg-list li").eq(i).find(".remarks").html(remarks);
									$(".mailbox-inbox .msg-list li").eq(i).find(".chat_content").html(htmlEncodeJQ(msgList[i].content));
									$(".mailbox-inbox .msg-list li").eq(i).find(".date").html(msgList[i].updatetime);
									var newClass = "item-li "+msgList[i].username
									$(".mailbox-inbox .msg-list li").eq(i).attr("class", newClass);
									$(".mailbox-inbox .msg-list li").eq(i).attr("partyid", msgList[i].partyid);
								}
							}
							var onClass = "."+$(".title h1").html();
							$(".item-li").removeClass("item-li-on");
							var partyid_old = $("#partyid").val();
							var partyDiv = $(".item-li[partyid='"+partyid_old+"']");
							if(partyDiv.length==0){
								$(".item-li").eq(0).click();
							}else{
								$(".item-li[partyid='"+partyid_old+"']").addClass("item-li-on");
							}
							
							if(partyid){
								
								var offetTop = $(".msg-list li[partyid="+partyid+"]").offset().top-120;
								$(".msg-list").animate({
									scrollTop: offetTop
								}, 500);
								$(".msg-list li[partyid="+partyid+"]").click();
								
							}
							
							// 未读数
							$(".un-num").html($(".item-li-on .unread").html());
							if($(".item-li-on .unread").html()>0){
								$(".un-num").show();
							}else{
								$(".un-num").hide();
							}
							
						}
					},
					error: function(err) {}
				})
			}
			
			
			//创建新用户消息列表
			function searchMsg() {
				var username = $("#mailboxsearch").val();
				$.ajax({
					type: 'GET',
					data: {
						uid: username,
						token:$("#chat_token").val()
					},
					url: "<%=basePath%>public/newAdminOnlineChatAction!create.action",
					success: function(data) {
						var res = $.parseJSON(data);
						if (res.code == 0) {
							getMsgList(res.data);
						}else if (res.code == 1) {
							swal({title:res.msg,timer:2000});
						}
						$("#mailboxsearch").val('');
					},
					error: function(err) {}
				})
			}
			
			//点击查看图片
			$(".conv").on("click",".img-loading",function(e){
				var _this = $(this);
				_this.attr("src", '<%=basePath%>img/chat/loading.gif');
				$.ajax({
					type: 'GET',
					data: {
						message_id: $(this).attr("id"),
						token:$("#chat_token").val()
					},
					url: "<%=basePath%>public/newAdminOnlineChatAction!getOnlineChatMessage.action",
					success: function(data) {
						var res = $.parseJSON(data);
						_this.attr("src", res.data.content);
						_this.removeClass("img-loading");
					},
					error: function(err) {}
				})
				e.stopPropagation();
			})
			
			var isOpenBot = false;//是否初始化置底操作，每次进入用户聊天页面初始一次
			function bottomSetInterval(){
				// 定时检查是否需要滚动条置底操作
				setInterval(function(){
					var scrollHeight = $(".conv")[0].scrollHeight
					if($("#isScroll").val()!=1){
						$(".fixed-right-b").hide();
						$(".conv").animate({
							scrollTop: scrollHeight
						}, 500);
					}else{
						$(".fixed-right-b").show();
					}
				},700)
			}
			
			function goBottom(){
				$(".bot-list-loading").show();
				// 滚动到底部
				setTimeout(function(){
					// 滚动到底部
					var scrollHeight = $(".conv")[0].scrollHeight
					$(".conv").animate({
						scrollTop: scrollHeight
					}, 500);
				},1000);
				getMsgDetailList($("#partyid").val(),false)
				getMsgDetailList($("#partyid").val(),true)
				
				$("#isScroll").val(0);
				
				// 未读数
				$(".un-num").html(0);
				$(".un-num").hide();
			}
			
			// 聊天记录列表
			function getMsgDetailList(partyid,show_img) {
				if(show_img){return}
				$.ajax({
					type: 'GET',
					data: {
						message_id: '',
						partyid: partyid,
						show_img: show_img,
						token:$("#chat_token").val()
					},
					url: "<%=basePath%>public/newAdminOnlineChatAction!list.action",
					success: function(data) {
						$(".conv-loading").hide();
						var res = $.parseJSON(data);
						if (res.code == 0) {
							if(show_img){
								var msgDetailList = res.data;
								for (var i = 0; i < msgDetailList.length; i++) {
									var classId = "." + msgDetailList[i].id;
									if($(classId).hasClass("img-show")){
										$(classId).attr('src',msgDetailList[i].content);
										$(classId).removeClass("img-loading");
									}
								}
							}else{
								var msgDetailList = res.data.reverse();
								var msgDetailContent = '';
								if(msgDetailList.length>0&&!$("#message_id").val()){
									$("#message_id").val(msgDetailList[0].id);
								}
								for (var i = 0; i < msgDetailList.length; i++) {
									var divid = "#" + msgDetailList[i].id;
									if($(divid).attr("timeid")){continue}
									if($(divid).html()){continue}
									
									// if ('时间') {
										msgDetailContent += '<div id="'
										+ msgDetailList[i].id + '"><li class="date">'
										+ msgDetailList[i].createtime + '</li>'
									// }
									if (msgDetailList[i].send_receive == 'receive') {
										var className = "";
										if (msgDetailList[i].delete_status == -1) {
											className = "color-gray";
										}else{
											className = "";
										}
										if (msgDetailList[i].type == 'img') {
											if(msgDetailList[i].content){//如果图片存在就显示图片
												msgDetailContent += '<li class="right-msg '+className+'"><img src="'
												+'<%=basePath%>img/chat/my-ico.png' + '" alt="img" class="img"><img src="'
												+ msgDetailList[i].content +'" alt="img" class="ballon img-show '
												+ msgDetailList[i].id +'"></li></div>'
											}else{//如果图片不存在就显示加载中图片
												msgDetailContent += '<li class="right-msg '+className+'"><img src="'
												+'<%=basePath%>img/chat/my-ico.png' + '" alt="img" class="img"><img src="'
												+ '<%=basePath%>img/chat/clickshow.png' +'" alt="img" class="ballon img-show img-loading " id="'
												+ msgDetailList[i].id +'"></li></div>'
											}
										}else{
											msgDetailContent += '<li class="right-msg '+className+'"><img src="'
											+'<%=basePath%>img/chat/my-ico.png' + '" alt="img" class="img"><p class="ballon color1">'
											+ htmlEncodeJQ(msgDetailList[i].content) + '</p></li></div>'
										}
								
									} else if (msgDetailList[i].send_receive == 'send') {
								
										if (msgDetailList[i].type == 'img') {
											if(msgDetailList[i].content){
												msgDetailContent += '<li><img src="'
												+'<%=basePath%>img/chat/my-ico2.png' + '" alt="img" class="img"><br><img src="'
												+ msgDetailList[i].content +'" alt="img" class="img-show '
												+ msgDetailList[i].id +'"></li></div>'
											}else{
												msgDetailContent += '<li><img src="'
												+'<%=basePath%>img/chat/my-ico2.png' + '" alt="img" class="img"><br><img src="'
												+ '<%=basePath%>img/chat/clickshow.png' +'" alt="img" class="img-show img-loading" id="'
												+ msgDetailList[i].id +'"></li></div>'
											}
										}else{
											msgDetailContent += '<li><img src="'
											+'<%=basePath%>img/chat/my-ico2.png' + '" alt="img" class="img"><p class="ballon color2">'
											+ htmlEncodeJQ(msgDetailList[i].content) + '</p></li></div>'
										}
								
									}
									if(partyid==$("#partyid").val()){
										$(".conv").append(msgDetailContent);
										msgDetailContent = '';
									}
								}
								if(typeof vxDecorateMessages === "function"){ vxDecorateMessages(msgDetailList); }
								
							}
							
							
							if($("#isScroll").val() == 0){
								var scrollHeight = $(".conv")[0].scrollHeight
								$(".conv").animate({
									scrollTop: scrollHeight
								}, 500);
								if(!isOpenBot){
									// 滚动到底部
									setTimeout(function(){
										// 滚动到底部
										var scrollHeight = $(".conv")[0].scrollHeight
										$(".conv").animate({
											scrollTop: scrollHeight
										}, 500);
									},1000);
									isOpenBot = true;
								}
							}
							$(".bot-list-loading").hide();
							
						}
					},
					error: function(err) {
						$(".bot-list-loading").hide();
					}
				})
			}
			
			var timeout;//用于存储定时器的变量
		 //鼠标点击事件，用户判断是否用鼠标拖动滚动条
			$(".conv").mousedown(function(e) {
					timeout= setTimeout(function() {
						$(".conv").scroll(function() {
							$("#isScroll").val(1);
							var scroH = $(".conv").scrollTop();  //滚动高度
							var scrollHeight = $(".conv")[0].scrollHeight
							scroH = Math.ceil(scroH);
							chatHeight = $(".conv").height() + 40;
							if (scroH+chatHeight>=scrollHeight){  //滚动条滑到底部啦
								$("#isScroll").val(0);
							} else{
								$("#isScroll").val(1);
							}
						})
						 
					}, 200);//鼠标按下0.2秒后发生事件
			});
			$(document).mouseup(function() {
					clearTimeout(timeout);//清理掉定时器
			});
			$(document).mouseout(function() {
					clearTimeout(timeout);//清理掉定时器
			});
			
			
			// 鼠标滚动事件
			$(document).on("mousewheel DOMMouseScroll", function (e) {
				chatHeight = $(".conv").height() + 40;
				$("#isScroll").val(1);
				var scroH = $(".conv").scrollTop();  //滚动高度
				var scrollHeight = $(".conv")[0].scrollHeight
				scroH = Math.ceil(scroH);
				var delta = (e.originalEvent.wheelDelta && (e.originalEvent.wheelDelta > 0 ? 1 : -1)) ||  // chrome & ie
								(e.originalEvent.detail && (e.originalEvent.detail > 0 ? -1 : 1));              // firefox
				if (delta > 0) {
					// 向上滚
					if(scroH<200&&scrollHeight>chatHeight){
						var page_no = $("#pageno").val();
						page_no ++;
						$("#pageno").val(page_no);
						if($("#hasmore").val() == 1){
							getMsgDetailMoreList($("#partyid").val(),false);
							getMsgDetailMoreList($("#partyid").val(),true);
						}
					}
				} else if (delta < 0) {
					// 向下滚
					if (scroH+chatHeight+100>=scrollHeight){  //滚动条滑到底部啦
						$("#isScroll").val(0);
					} else{
						$("#isScroll").val(1);
					}
				}
			});
			
			// 上一页消息内容列表
			function getMsgDetailMoreList(partyid,show_img) {
				$.ajax({
					type: 'GET',
					data: {
						message_id: $("#message_id").val(),
						partyid: partyid,
						show_img: show_img,
						token:$("#chat_token").val()
					},
					url: "<%=basePath%>public/newAdminOnlineChatAction!list.action",
					success: function(data) {
						var res = $.parseJSON(data);
						if (res.code == 0) {
							if(show_img){
								var msgDetailList = res.data;
								for (var i = 0; i < msgDetailList.length; i++) {
									var classId = "." + msgDetailList[i].id;
									if($(classId).hasClass("img-show")){
										$(classId).attr('src',msgDetailList[i].content);
										$(classId).removeClass("img-loading");
									}
								}
							}else{
								var msgDetailList = res.data;
								var msgDetailContent = '';
								if(msgDetailList.length==0){
									$("#hasmore").val(0);
									return
								}
								$("#message_id").val(msgDetailList[msgDetailList.length-1].id);
								for (var i = 0; i < msgDetailList.length; i++) {
									var divid = "#" + msgDetailList[i].id;
									if($(divid).html()){continue}
									// if ('时间') {
										msgDetailContent += '<div id="'
										+ msgDetailList[i].id + '"><li class="date">'
										+ msgDetailList[i].createtime + '</li>'
									// }
									if (msgDetailList[i].send_receive == 'receive') {
										var className = "";
										if (msgDetailList[i].delete_status == -1) {
											className = "color-gray";
										}else{
											className = "";
										}
										if (msgDetailList[i].type == 'img') {
											if(msgDetailList[i].content){
												msgDetailContent += '<li class="right-msg '+className+'"><img src="'
												+'<%=basePath%>img/chat/my-ico.png' + '" alt="img" class="img"><br><img src="'
												+ msgDetailList[i].content +'" alt="img" class="img-show '
												+ msgDetailList[i].id +'"></li></div>'
											}else{
												msgDetailContent += '<li class="right-msg '+className+'"><img src="'
												+'<%=basePath%>img/chat/my-ico.png' + '" alt="img" class="img"><br><img src="'
												+ '<%=basePath%>img/chat/clickshow.png' +'" alt="img" class="img-show img-loading" id="'
												+ msgDetailList[i].id +'"></li></div>'
											}
										}else{
											msgDetailContent += '<li class="right-msg '+className+'"><img src="'
											+'<%=basePath%>img/chat/my-ico.png' + '" alt="img" class="img"><p class="ballon color1">'
											+ htmlEncodeJQ(msgDetailList[i].content) + '</p></li></div>'
										}
				
									} else if (msgDetailList[i].send_receive == 'send') {
				
										if (msgDetailList[i].type == 'img') {
											if(msgDetailList[i].content){
												msgDetailContent += '<li><img src="'
												+'<%=basePath%>img/chat/my-ico2.png' + '" alt="img" class="img"><img src="'
												+ msgDetailList[i].content +'" alt="img" class="img-show '
												+ msgDetailList[i].id +'"></li></div>'
											}else{
												msgDetailContent += '<li><img src="'
												+'<%=basePath%>img/chat/my-ico2.png' + '" alt="img" class="img"><img src="'
												+ '<%=basePath%>img/chat/clickshow.png' +'" alt="img" class="img-show img-loading" id="'
												+ msgDetailList[i].id +'"></li></div>'
											}
										}else{
											msgDetailContent += '<li><img src="'
											+'<%=basePath%>img/chat/my-ico2.png' + '" alt="img" class="img"><p class="ballon color2">'
											+ htmlEncodeJQ(msgDetailList[i].content) + '</p></li></div>'
										}
				
									}
									$(".conv").prepend(msgDetailContent);
									msgDetailContent = '';
								}
								if(typeof vxDecorateMessages === "function"){ vxDecorateMessages(msgDetailList); }
								// $(".conv>li").eq(0).before(msgDetailContent);
							}
			
						}
					},
					error: function(err) {}
				})
			}
			
			
			
			// 图片点击事件
			$(".conv").on("click","img",function(){
				var imgUrl = $(this).attr("src");
				
				if(imgUrl.indexOf("clickshow") >= 0 ||imgUrl.indexOf("loading") >= 0 ){return}
// 				$(".bigImg").show();
// 				$(".bigImg img").attr("src", imgUrl);

				var newwin=window.open()
				var height="height:"+window.screen.height+";";
				var width="width:"+window.screen.width+";";
// 				var height="height:"+window.screen.availHeight+";";
// 				var width="width:"+window.screen.availWidth+";";
				newwin.document.write("<div style='display: table-cell;text-align: center;vertical-align: middle;background: #0e0e0e;"+height+width+"'><img src="+imgUrl+" /></div>")
			})
			$(".bigImg").click(function(){
				$(".bigImg").hide();
			})
			
			function clearChatList(){
				// 更改用户聊天记录时，清除定时器
				clearInterval(setInt);
				setInt = null;
				$(".t_bz").html("");
				$(".usercode").html("");
				$(".recom_parent_name").html("");
// 				$(".login_status").html("");
// 				$(".login_status").removeClass("login_status-success");
				$(".login_ip").html("");
				$(".last_login_time").html("");
				$(".create_time").html("");
				$(".role_name").html("");
				$(".conv").html("");
				
				// 重置是否有上一页 0无/1有
				$("#hasmore").val(1);
				
				
				$("#isScroll").val(0);
				$("#pageno").val(1);
				$(".conv").html('');
			}
			
			//点击左侧用户列表
			$(".msg-list").on("click",".item-li",function(){
				isOpenBot = false;
				$(".conv-loading").show();
				
				clearChatList();
				
				var partyid = $(this).attr("partyid");
				$("#partyid").val(partyid);
				$(".title h1").html($(this).find(".fromname").html());
				
				$(".item-li").removeClass("item-li-on");
				$(this).addClass("item-li-on");
				
				//清空翻页message_id
				$("#message_id").val("");
				
				// 获取用户详细信息
				getUserInfo();
				
				// 重新打开定时器，定时刷新用户列表与聊天记录
				setInt = setInterval(function(){
					getMsgList();
					
					/* var scroH = $(".conv").scrollTop();  //滚动高度
					var scrollHeight = $(".conv")[0].scrollHeight
					if($("#partyid").val()&&$("#isScroll").val()==0&&scroH>0&&(scrollHeight-scroH)<=340){
						//聊天记录在第一页 滚动条在底部 无未读数 当前有聊天时，刷新聊天记录
						getMsgDetailList($("#partyid").val(),false)
						getMsgDetailList($("#partyid").val(),true)
					} */
				},1000)
				
				getMsgDetailList(partyid,false);
				getMsgDetailList(partyid,true);
			})
			
			
			// 定时刷新用户列表与聊天记录
			function chat_interval(){
				getMsgList();
				setInt = setInterval(function(){
					getMsgList();
					
					/* var scroH = $(".conv").scrollTop();  //滚动高度
					var scrollHeight = $(".conv")[0].scrollHeight
					if($("#partyid").val()&&$("#isScroll").val()==0&&scroH>0&&(scrollHeight-scroH)<=340){
						//聊天记录在第一页 滚动条在底部 无未读数 当前有聊天时，刷新聊天记录
						getMsgDetailList($("#partyid").val(),false)
						getMsgDetailList($("#partyid").val(),true)
					} */
				},1000)
			}
			function chat_interval_clear(){
				clearInterval(setInt);
				setInt = null;
			}
			$(".panel-body-chat").keypress(function (e){
				var stat = false;
				if(e.keyCode == 10){
					sendMsg("text");
				}
			}) 
			
			$("#unsend-btn").hide();
			$("#send-btn").show();
			//补全0
		    function completeDate(value) {
		        return value < 10 ? "0"+value:value;
		    }
			// 发送消息
			function sendMsg(type) {
				if(!$("#send-textarea").val()){
					swal("请输入内容");
					return
				}
				if(!$("#send-textarea").val().trim()){
					swal("请输入有效内容");
					return
				}
				/* $("#unsend-btn").show();
				$("#send-btn").hide();
				$("#send-textarea").attr("disabled","disabled") */
				var nowDate = new Date();
				var send_time_stmp = nowDate.getTime();
				var mon = nowDate.getMonth() + 1;       
				var day = nowDate.getDate();
				var colon = ":";
		        var h = nowDate.getHours();
		        var m = nowDate.getMinutes();
				var currDate = (mon<10?"0"+mon:mon) + "-"+(day<10?"0"+day:day)+ " " + completeDate(h) + colon + completeDate(m);
				var addCont = '<div id="'
				+ send_time_stmp +'"><li class="date">'
				+ currDate +'</li><li class="right-msg"><img src="'
				+'<%=basePath%>img/chat/my-ico.png' + '" alt="img" class="img"><p class="ballon color1">'
				+ $("#send-textarea").val() +'<span class="msg-img"></span></p></li></div>';
				
				$(".conv").append(addCont);
				
					$("#isScroll").val(0)
					$.ajax({
						type: 'POST',
// 						timeout: 8000,
						data: {
							type: type,
							content: encodeURI($("#send-textarea").val()),
							partyid: $("#partyid").val(),
							token:$("#chat_token").val(),
							send_time_stmp: send_time_stmp,
							quote_id: (typeof vxQuoteGetId === "function" ? vxQuoteGetId() : ""),
							quote_content: (typeof vxQuoteGetContent === "function" ? encodeURIComponent(vxQuoteGetContent()) : "")
						},
						url: "<%=basePath%>public/newAdminOnlineChatAction!send.action",
						success: function(data) {
							var res = $.parseJSON(data);
							var msgId = "#" + res.data.send_time_stmp;
							if (res.code == 0) {
								$(msgId).remove();
								getMsgDetailList($("#partyid").val(),false);
								getMsgDetailList($("#partyid").val(),true);
								if(typeof vxQuoteClear === "function"){ vxQuoteClear(); }
								if(typeof vxRefreshReadSoon === "function"){ vxRefreshReadSoon(); }
								$("#send-textarea").val('');
								
							}else if (res.code == 1) {
								$(msgId).find(".msg-img").addClass("msg-img-null");
								swal(res.msg);
							}
							/* $("#unsend-btn").hide();
							$("#send-btn").show();
							$("#send-textarea").removeAttr("disabled") */
							$("#send-textarea").focus();
						},
						error: function(err) {
							var msgId = "#" + send_time_stmp;
							$(msgId).find(".msg-img").addClass("msg-img-null");
							$("#send-textarea").val('');
							/* $("#unsend-btn").hide();
							$("#send-btn").show();
							$("#send-textarea").removeAttr("disabled") */
							$("#send-textarea").focus();
						}
					})
					$("#send-textarea").val('');
			}

			// 清除输入框文字
			function clearSendWord() {
				$("#send-textarea").val('');
			}
			
			// 删除聊天
			function deleteUser(){
				swal({
					title : "是否确认移除?",
					text : "移除当前列表后聊天记录不会删除，产生新消息该用户将重新分配给在线客服",
					type : "warning",
					showCancelButton : true,
					confirmButtonColor : "#DD6B55",
					confirmButtonText : "确认",
					cancelButtonText: "取消",
// 					closeOnConfirm : false
				}, function(isConfirm){
					if (isConfirm) {
						
						$.ajax({
							type: 'GET',
							data: {
								partyid: $("#partyid").val(),
								token:$("#chat_token").val()
							},
							url: "<%=basePath%>public/newAdminOnlineChatAction!del.action",
							success: function(data) {
								var res = $.parseJSON(data);
								if (res.code == 0) {
									swal("已移除!");
                
									$("#partyid").val('');
									$(".title h1").html('');
// 									clearInterval(setInt);
// 									setInt = null;
									clearChatList();
									getMsgList();
								}
							},
							error: function(err) {}
						})
					} 
				});
				
			}

			// 图片上传
			$(".photo-add").click(function() {
				$('#upload').click();
			})
			$('#upload').on('change', function(event) {
				var $file = event.currentTarget;
				var file = $file.files[0];				
				if (!file) {return}

				var windowURL = window.URL || window.webkitURL;
				var dataURL = windowURL.createObjectURL(file);
				var timeId = new Date().getTime();
				
				var loadingImg = '<div timeid="'
					+ timeId +'"><li class="date"></li><li class="right-msg" id="loadingimg"><img src="'
					+'<%=basePath%>img/chat/my-ico.png' + '" alt="img" class="img"><br><img timeId="'
					+ timeId +'" src="'
					+ '<%=basePath%>img/chat/loading.gif' +'" alt="img" class="ballon img-show img-loading"></li></div>'
				
				$(".conv").append(loadingImg);
				goBottom();
				
				if (!/image\/\w+/.test(file.type)) {
					alert("只能选择图片");
					return false;
				}

				var formData = new FormData();
				formData.append("file", file);
				
				$.ajax({
			    	type: "POST",
			        url: "<%=basePath%>normal/uploadimg!execute.action?random=" + Math.random(),
					data: formData,
					dataType: "json",
			    	contentType: false,  
			        processData: false, 
					success : function(data) {
						sendFile(data.data, timeId, dataURL);
					},
					error : function(XMLHttpRequest, textStatus, errorThrown) {
						console.log("请求错误");
					}
				});
			});
			function sendFile(content, timeId, dataURL) {
				var formData = new FormData();
				formData.append("content", content);
				formData.append("partyid", $("#partyid").val());
				formData.append("type", "img");
				formData.append("token", $("#chat_token").val());
				
				$.ajax({
						url: "<%=basePath%>public/newAdminOnlineChatAction!send.action",
						dataType:'json',
						type:'POST',
						data: formData,
						processData : false, // 使数据不做处理
						contentType : false, // 不要设置Content-Type请求头
						success: function(data){
							var res = data;							
							if (res.code == 0) {
								var timeChoose = $("[timeid="+ timeId +"]");
								timeChoose.attr("id", res.data.chat_id);
								timeChoose.find(".date").html(res.data.updatetime);
								timeChoose.find(".img-show").attr("src",dataURL);
								timeChoose.find(".img-show").removeClass("img-loading");
								getMsgDetailList($("#partyid").val(),false);
								getMsgDetailList($("#partyid").val(),true);
								// $(".item-image").attr("src", "<%=basePath%>img/chat/icon-add-old.png");
							}else if (res.code == 1) {
								swal(res.msg);
							}
							$('#upload').val("");
						},
						error:function(response){
							$("#loadingimg").remove();
							$('#upload').val("");
						}
				});
			}
			
			function getUserInfo(){
				$.ajax({
					type: 'GET',
					data: {
						partyid: $("#partyid").val(),
						token:$("#chat_token").val()
					},
					url: "<%=basePath%>public/newAdminOnlineChatAction!getUserInfo.action",
					success: function(data) {
						var res = $.parseJSON(data);
						if (res.code == 0) {
							if(res.data.partyId==$("#partyid").val()){

					            var remarks = "";
					            if(res.data.remarks){
					            	remarks = "(" + res.data.remarks + ")";
					            }
								$(".t_bz").html(remarks);
								$(".usercode").html(res.data.usercode);
								$(".recom_parent_name").html(res.data.recom_parent_name);
								$(".login_ip").html(res.data.login_ip);
								$(".last_login_time").html(res.data.last_login_time);
								$(".create_time").html(res.data.create_time);
								var role_name = "";
								if(!res.data.role_name){
									role_name = "游客"
								}
								if(res.data.role_name=="MEMBER"){
									role_name = "正式用户"
								}
								if(res.data.role_name=="GUEST"){
									role_name = "演示用户"
								}
								if(res.data.role_name=="AGENT"){
									role_name = "代理商"
								}
								if(res.data.role_name=="AGENTLOW"){
									role_name = "代理商"
								}
								$(".role_name").html(role_name);
								
							}
						}
					},
					error: function(err) {}
				})
				
			}
			
			function openBz(){
		        $(".title-bz").hide();
		        $(".user-bz").show();
		        $(".user-bz").focus();
		    }
		      
		    function setBz(){
		        $(".title-bz").show();
		        $(".user-bz").hide();
				$.ajax({
					type: 'GET',
					data: {
						partyid: $("#partyid").val(),
						remarks: encodeURI($(".user-bz").val()),
						token:$("#chat_token").val()
					},
					url: "<%=basePath%>public/newAdminOnlineChatAction!resetRemarks.action",
					success: function(data) {
						var res = $.parseJSON(data);
						if (res.code == 0) {
							$(".user-bz").val("");
							getUserInfo();
						}
					},
					error: function(err) {}
				})
				
			}
			
		    function getChatToken(){
				$.ajax({
					type: 'GET',
					async:false,
					data: {
						
					},
					url: "<%=basePath%>public/newAdminOnlineChatAction!getChatToken.action",
					success: function(data) {
						var res = $.parseJSON(data);
						if (res.code == 0) {
							$("#chat_token").val(res.data);
						}
					},
					error: function(err) {}
				})
				
			}
		    
		    // 右键事件
		    document.getElementById("conv-all").oncontextmenu = function(e){
	    	　　return false;
	    	}
		    $(document).click(function (e) {
		        var $target = $(e.target);    //点击表情选择按钮和表情选择框以外的地方 隐藏表情选择框
		        if (!$target.is('.msg-back')) {
		        	$(".msg-back").remove();
		        }
		    });
		    $(".conv").on("mousedown",".right-msg .ballon",function(e){
				  if($(this).parent().hasClass("color-gray")){return}
		          if(3 == e.which){
		        	 	$(".msg-back").remove();
						var htmlCon = '<div class="msg-back">撤回</div>'
		          }
		          $(this).parent().append(htmlCon);
			})
			
			$(".conv").on("click",".msg-back",function(e){
				var messageId = $(this).parent().parent().attr("id");
				var _this = $(this);
				swal({
					title : "是否确认撤回?",
					text : "",
					type : "warning",
					showCancelButton : true,
					confirmButtonColor : "#DD6B55",
					confirmButtonText : "确认",
					cancelButtonText: "取消",
// 					closeOnConfirm : false
				}, function(isConfirm){
					if (isConfirm) {
						
						$.ajax({
							type: 'GET',
							async:false,
							data: {
								message_id: messageId,
								token:$("#chat_token").val()
							},
							url: "<%=basePath%>public/newAdminOnlineChatAction!deleteOnlineChatMessage.action",
							success: function(data) {
								var res = $.parseJSON(data);
								if (res.code == 0) {
									_this.parent().addClass("color-gray");
									if(typeof vxOnRecalled === "function"){ vxOnRecalled(_this.parent()); }
									$(".msg-back").remove();
									setTimeout(function(){swal("已撤回！");},500)
								}else{
									setTimeout(function(){swal(res.msg);},500)
								}
							},
							error: function(err) {}
						})
						
					} 
				});
				
				
			})
		</script>
</c:if>

<div id="vx-quick-reply-modal" role="dialog" aria-modal="true" aria-labelledby="vx-quick-reply-title">
  <div id="vx-quick-reply-card">
    <div class="vx-qr-head">
      <div>
        <h4 id="vx-quick-reply-title">快捷回复设置</h4>
        <p id="vx-quick-reply-subtitle">共 5 条 · 中文/英文对照，修改后自动保存</p>
      </div>
      <button type="button" class="vx-qr-close" id="vx-quick-reply-close" title="关闭" aria-label="关闭">×</button>
    </div>
    <div class="vx-qr-add">
      <input type="text" id="vx-quick-reply-new" maxlength="200" placeholder="中文内容（必填）">
      <input type="text" id="vx-quick-reply-new-en" maxlength="300" placeholder="English content（必填）">
      <button type="button" class="vx-qr-btn vx-qr-btn-primary" id="vx-quick-reply-add">添加</button>
    </div>
    <div class="vx-qr-listwrap">
      <div id="vx-quick-reply-items"></div>
    </div>
    <div class="vx-qr-foot">
      <p class="vx-qr-tip">提示：点击快捷语按钮自动填入对应英文；按住 Shift 点击填入中文原文；中文与 English 均为必填，所有修改即时自动保存。</p>
      <div class="vx-qr-foot-actions">
        <button type="button" class="vx-qr-btn" id="vx-quick-reply-reset">恢复默认</button>
        <button type="button" class="vx-qr-btn vx-qr-btn-primary" id="vx-quick-reply-done">完成</button>
      </div>
    </div>
  </div>
</div>
<div id="vx-quick-reply-toast"></div>

<script>
/* ===================== 快捷回复 Quick Reply（中英对照 v3） =====================
 * 数据保存在 localStorage（vexus_admin_quick_replies_v3），结构 [{zh:"中文", en:"English"}]。
 * 首次升级自动迁移旧 key（vexus_admin_quick_replies + vexus_quick_reply_en_cache 的英文缓存）。
 * 点击快捷语按钮：自动填入对应英文；Shift+点击填入中文原文（不再调用机器翻译）。
 * 添加 / 编辑必须同时填写中文与 English；所有修改即时自动保存。
 * 弹窗只能通过「完成 / × / Esc」关闭：点击遮罩不会关闭，输入草稿自动保留。
 */
(function(){
  'use strict';

  var KEY='vexus_admin_quick_replies_v3';
  var LEGACY_KEY='vexus_admin_quick_replies';
  var LEGACY_EN_KEY='vexus_quick_reply_en_cache';
  var DRAFT_KEY='vexus_admin_quick_replies_draft_v3';
  var MAX_LEN=200;
  var MAX_EN_LEN=300;

  var DEFAULTS=[
    {zh:'您好，请问有什么可以帮您？', en:'Hello, how can I help you?'},
    {zh:'请稍等，我正在为您查询。', en:'Please wait a moment, I am checking this for you.'},
    {zh:'请提供您的 UID 或订单号，方便帮您核实。', en:'Please provide your UID or order number so I can verify it for you.'},
    {zh:'提现前请确认提现网络和收款地址一致。', en:'Before withdrawing, please make sure the withdrawal network matches your receiving address.'},
    {zh:'感谢您的耐心等待。', en:'Thank you for your patience.'}
  ];

  var state={
    list: [],
    editingIndex: -1,
    editZh: '',
    editEn: '',
    draft: { newZh:'', newEn:'', composerZh:'', composerEn:'', edit:null },
    resetArmed: false,
    toastTimer: null,
    resetTimer: null
  };

  function el(id){ return document.getElementById(id); }
  function storeGet(k){ try{ return localStorage.getItem(k); }catch(e){ return null; } }
  function storeSet(k,v){ try{ localStorage.setItem(k,v); }catch(e){} }
  function normalizeZh(t){
    return String(t==null ? '' : t).replace(/\r\n?/g,'\n').replace(/\s+$/,'').replace(/^\s+/,'').slice(0, MAX_LEN);
  }
  function normalizeEn(t){
    return String(t==null ? '' : t).replace(/\r\n?/g,' ').replace(/\s+/g,' ').replace(/^\s+|\s+$/g,'').slice(0, MAX_EN_LEN);
  }
  function clonePair(p){ return { zh:p.zh, en:p.en }; }
  function pairKey(zh){ return String(zh==null?'':zh).replace(/\s/g,''); }
  function findDupZh(zh, exceptIndex){
    var k=pairKey(zh);
    for(var i=0;i<state.list.length;i++){
      if(exceptIndex!=null && i===exceptIndex) continue;
      if(pairKey(state.list[i].zh)===k) return true;
    }
    return false;
  }

  /* ---------------- 数据读写（含旧数据迁移） ---------------- */
  function readLegacyEnCache(){
    var out={};
    try{
      var raw=storeGet(LEGACY_EN_KEY);
      if(raw){ var o=JSON.parse(raw); if(o && typeof o==='object') out=o; }
    }catch(e){}
    return out;
  }
  function migrateLegacy(){
    var cache=readLegacyEnCache();
    var raw=storeGet(LEGACY_KEY);
    if(raw===null) return null;
    var arr=null;
    try{ var parsed=JSON.parse(raw); if(Array.isArray(parsed)) arr=parsed; }catch(e){ arr=null; }
    if(!arr || !arr.length) return null;
    var out=[];
    for(var i=0;i<arr.length;i++){
      var item=arr[i];
      var zh=normalizeZh(typeof item==='string' ? item : (item && item.text) || '');
      if(!zh) continue;
      var en=normalizeEn(cache[zh] || '');
      out.push({ zh:zh, en:en });
    }
    return out.length ? out : null;
  }
  function loadList(){
    var raw=storeGet(KEY);
    if(raw!==null){
      try{
        var arr=JSON.parse(raw);
        if(Array.isArray(arr)){
          var out=[];
          for(var i=0;i<arr.length;i++){
            var item=arr[i];
            var zh='', en='';
            if(typeof item==='string'){ zh=normalizeZh(item); }
            else if(item && typeof item==='object'){
              zh=normalizeZh(item.zh!=null ? item.zh : item.text);
              en=normalizeEn(item.en);
            }
            if(zh) out.push({ zh:zh, en:en });
          }
          return out;
        }
      }catch(e){}
    }
    var migrated=migrateLegacy();
    if(migrated){
      state.list=migrated;
      persistList();
      if(migrated.some(function(p){ return !p.en; })){
        setTimeout(function(){ notify('已迁移旧快捷语：部分缺少英文，请在「快捷回复设置」中补充'); }, 1000);
      }
      return migrated;
    }
    return DEFAULTS.map(clonePair);
  }
  function persistList(){ storeSet(KEY, JSON.stringify(state.list)); }

  function loadDraft(){
    var out={ newZh:'', newEn:'', composerZh:'', composerEn:'', edit:null };
    var raw=storeGet(DRAFT_KEY);
    if(!raw) return out;
    try{
      var d=JSON.parse(raw);
      if(d && typeof d==='object'){
        out.newZh = typeof d.newZh==='string' ? d.newZh : '';
        out.newEn = typeof d.newEn==='string' ? d.newEn : '';
        out.composerZh = typeof d.composerZh==='string' ? d.composerZh : '';
        out.composerEn = typeof d.composerEn==='string' ? d.composerEn : '';
        if(d.edit && typeof d.edit.index==='number' && typeof d.edit.zh==='string'){
          out.edit={ index:d.edit.index, zh:d.edit.zh, en:typeof d.edit.en==='string' ? d.edit.en : '' };
        }
      }
    }catch(e){}
    return out;
  }
  function persistDraft(){
    if(state.editingIndex>=0){
      state.draft.edit={ index:state.editingIndex, zh:state.editZh, en:state.editEn };
    }
    storeSet(DRAFT_KEY, JSON.stringify(state.draft));
  }

  /* ---------------- 轻提示（支持撤销） ---------------- */
  function hideToast(){
    var t=el('vx-quick-reply-toast');
    if(t) t.classList.remove('vx-open');
    if(state.toastTimer){ clearTimeout(state.toastTimer); state.toastTimer=null; }
  }
  function notify(msg, undoLabel, undoFn){
    var t=el('vx-quick-reply-toast');
    if(!t) return;
    t.innerHTML='';
    var span=document.createElement('span');
    span.textContent=msg;
    t.appendChild(span);
    if(typeof undoFn==='function'){
      var u=document.createElement('button');
      u.type='button';
      u.className='vx-qr-toast-undo';
      u.textContent=undoLabel||'撤销';
      u.onclick=function(){ hideToast(); undoFn(); };
      t.appendChild(u);
    }
    t.classList.add('vx-open');
    if(state.toastTimer) clearTimeout(state.toastTimer);
    state.toastTimer=setTimeout(hideToast, typeof undoFn==='function' ? 5000 : 2400);
  }

  /* ---------------- 填入输入框 ---------------- */
  function setSendText(text){
    var ta=el('send-textarea');
    if(!ta) return;
    ta.value=text || '';
    ta.focus();
    try{ ta.dispatchEvent(new Event('input',{bubbles:true})); }catch(e){}
  }

  /* ---------------- 渲染：输入框上方快捷语栏 ---------------- */
  function renderBar(flashZh){
    var box=el('vx-quick-reply-list');
    if(!box) return;
    box.innerHTML='';
    if(!state.list.length){
      var empty=document.createElement('span');
      empty.className='vx-qr-empty';
      empty.textContent='暂无快捷回复，点击右侧「＋ 添加」创建';
      box.appendChild(empty);
      return;
    }
    state.list.forEach(function(item, i){
      var b=document.createElement('button');
      b.type='button';
      b.className='vx-qr-chip';
      if(flashZh && item.zh===flashZh) b.className+=' vx-qr-flash';
      b.setAttribute('data-index', String(i));
      b.textContent=item.zh;
      b.title=item.zh + (item.en ? '\n' + item.en : '\n（缺少英文，请补充）') + '\n点击填入英文，Shift+点击填入中文';
      box.appendChild(b);
    });
    if(flashZh){
      var chips=box.querySelectorAll('.vx-qr-chip');
      for(var i=0;i<chips.length;i++){
        if(chips[i].textContent===flashZh){ scrollChipIntoView(chips[i]); break; }
      }
    }
  }
  function scrollChipIntoView(node){
    try{
      var box=el('vx-quick-reply-list');
      if(!box || !node) return;
      var left=node.offsetLeft - box.offsetLeft;
      if(left < box.scrollLeft || left + node.offsetWidth > box.scrollLeft + box.clientWidth){
        box.scrollLeft = left - 8;
      }
    }catch(e){}
  }

  /* ---------------- 渲染：设置弹窗列表 ---------------- */
  function updateSubtitle(){
    var sub=el('vx-quick-reply-subtitle');
    if(sub) sub.textContent='共 '+state.list.length+' 条 · 中文/英文对照，修改后自动保存';
  }
  function makeInput(role, value, placeholder, maxLen){
    var input=document.createElement('input');
    input.type='text';
    input.maxLength=maxLen;
    input.setAttribute('data-role', role);
    input.value=value || '';
    input.placeholder=placeholder || '';
    return input;
  }
  function renderModal(){
    var box=el('vx-quick-reply-items');
    if(!box) return;
    box.innerHTML='';

    if(!state.list.length){
      var empty=document.createElement('div');
      empty.className='vx-qr-empty-list';
      empty.textContent='暂无快捷回复，请在上方输入框中添加。';
      box.appendChild(empty);
    }

    state.list.forEach(function(item, i){
      var row=document.createElement('div');
      row.className='vx-qr-item'+(state.editingIndex===i ? ' vx-editing' : '');
      row.setAttribute('data-index', String(i));

      var num=document.createElement('span');
      num.className='vx-qr-num';
      num.textContent=String(i+1);
      row.appendChild(num);

      if(state.editingIndex===i){
        var editRow=document.createElement('div');
        editRow.className='vx-qr-editrow vx-qr-editrow-pair';
        editRow.appendChild(makeInput('edit-zh', state.editZh, '中文内容（必填）', MAX_LEN));
        editRow.appendChild(makeInput('edit-en', state.editEn, 'English content（必填）', MAX_EN_LEN));
        var save=document.createElement('button');
        save.type='button';
        save.className='vx-qr-btn vx-qr-btn-primary vx-qr-btn-sm';
        save.setAttribute('data-act','save-edit');
        save.textContent='保存';
        var cancel=document.createElement('button');
        cancel.type='button';
        cancel.className='vx-qr-btn vx-qr-btn-sm';
        cancel.setAttribute('data-act','cancel-edit');
        cancel.textContent='取消';
        editRow.appendChild(save);
        editRow.appendChild(cancel);
        row.appendChild(editRow);
      }else{
        var wrap=document.createElement('span');
        wrap.className='vx-qr-textwrap';
        var zh=document.createElement('span');
        zh.className='vx-qr-text vx-qr-zh';
        zh.textContent=item.zh;
        var en=document.createElement('span');
        en.className='vx-qr-text-en';
        if(item.en){
          en.textContent=item.en;
        }else{
          en.textContent='（未填写英文，点击编辑补充）';
          en.className+=' vx-qr-missing';
        }
        wrap.appendChild(zh);
        wrap.appendChild(en);
        row.appendChild(wrap);

        var acts=document.createElement('span');
        acts.className='vx-qr-item-actions';
        var bEdit=document.createElement('button');
        bEdit.type='button';
        bEdit.className='vx-qr-mini';
        bEdit.setAttribute('data-act','edit');
        bEdit.textContent='编辑';
        var bDel=document.createElement('button');
        bDel.type='button';
        bDel.className='vx-qr-mini vx-danger';
        bDel.setAttribute('data-act','del');
        bDel.textContent='删除';
        acts.appendChild(bEdit);
        acts.appendChild(bDel);
        row.appendChild(acts);
      }
      box.appendChild(row);
    });

    updateSubtitle();

    if(state.editingIndex>=0){
      var editZh=box.querySelector('[data-role="edit-zh"]');
      if(editZh){
        try{ editZh.focus(); editZh.setSelectionRange(editZh.value.length, editZh.value.length); }catch(e){ editZh.focus(); }
      }
    }
  }

  /* ---------------- 添加 / 编辑 / 删除 ---------------- */
  function flashChipByText(zh){
    var box=el('vx-quick-reply-list');
    if(!box) return;
    var chips=box.querySelectorAll('.vx-qr-chip');
    for(var i=0;i<chips.length;i++){
      if(chips[i].textContent===zh){
        chips[i].classList.remove('vx-qr-flash');
        void chips[i].offsetWidth;
        chips[i].classList.add('vx-qr-flash');
        scrollChipIntoView(chips[i]);
        return;
      }
    }
  }
  function addReplyPair(zhRaw, enRaw){
    var zh=normalizeZh(zhRaw);
    var en=normalizeEn(enRaw);
    if(!zh){ notify('请先填写中文快捷语'); return false; }
    if(!en){ notify('请填写对应的英文内容'); return false; }
    if(findDupZh(zh, null)){
      renderBar();
      flashChipByText(zh);
      notify('该快捷语已存在');
      return false;
    }
    state.list.push({ zh:zh, en:en });
    persistList();
    renderBar(zh);
    if(state.editingIndex>=0){ state.editingIndex=-1; state.editZh=''; state.editEn=''; state.draft.edit=null; }
    renderModal();
    notify('已添加快捷语');
    return true;
  }
  function removeReply(index){
    if(index<0 || index>=state.list.length) return;
    var pair=state.list[index];
    state.list.splice(index,1);
    if(state.editingIndex===index){ state.editingIndex=-1; state.editZh=''; state.editEn=''; state.draft.edit=null; }
    else if(state.editingIndex>index){ state.editingIndex--; }
    persistList();
    renderBar();
    renderModal();
    notify('已删除 1 条快捷语', '撤销', function(){
      var at=Math.min(index, state.list.length);
      state.list.splice(at,0,pair);
      if(state.editingIndex>=at) state.editingIndex++;
      if(state.draft.edit && state.draft.edit.index>=at) state.draft.edit.index++;
      persistList();
      persistDraft();
      renderBar(pair.zh);
      renderModal();
      notify('已撤销删除');
    });
  }
  function startEdit(index){
    if(index<0 || index>=state.list.length) return;
    state.editingIndex=index;
    var draftEdit=state.draft.edit;
    if(draftEdit && draftEdit.index===index){
      state.editZh=draftEdit.zh;
      state.editEn=draftEdit.en;
    }else{
      state.editZh=state.list[index].zh;
      state.editEn=state.list[index].en;
    }
    persistDraft();
    renderModal();
  }
  function cancelEdit(){
    state.editingIndex=-1;
    state.editZh='';
    state.editEn='';
    state.draft.edit=null;
    persistDraft();
    renderModal();
  }
  function saveEdit(){
    if(state.editingIndex<0) return;
    var index=state.editingIndex;
    var zh=normalizeZh(state.editZh);
    var en=normalizeEn(state.editEn);
    if(!zh){ notify('中文快捷语不能为空'); return; }
    if(!en){ notify('请填写对应的英文内容'); return; }
    if(findDupZh(zh, index)){ notify('该快捷语已存在'); return; }
    state.list[index]={ zh:zh, en:en };
    state.editingIndex=-1;
    state.editZh='';
    state.editEn='';
    state.draft.edit=null;
    persistList();
    persistDraft();
    renderBar(zh);
    renderModal();
    notify('已保存修改');
  }

  /* ---------------- 弹窗 / 内联输入 ---------------- */
  function ensureMounted(){
    var modal=el('vx-quick-reply-modal');
    if(modal && modal.parentNode!==document.body) document.body.appendChild(modal);
    var toast=el('vx-quick-reply-toast');
    if(toast && toast.parentNode!==document.body) document.body.appendChild(toast);
  }
  function openComposer(){
    var c=el('vx-quick-reply-composer');
    var zh=el('vx-quick-reply-composer-input');
    var en=el('vx-quick-reply-composer-input-en');
    if(!c || !zh) return;
    c.classList.add('vx-open');
    zh.value=state.draft.composerZh || '';
    if(en) en.value=state.draft.composerEn || '';
    setTimeout(function(){
      try{ zh.focus(); zh.setSelectionRange(zh.value.length, zh.value.length); }catch(e){ zh.focus(); }
    }, 30);
  }
  function closeComposer(){
    var c=el('vx-quick-reply-composer');
    var zh=el('vx-quick-reply-composer-input');
    var en=el('vx-quick-reply-composer-input-en');
    if(zh) state.draft.composerZh=zh.value;
    if(en) state.draft.composerEn=en.value;
    persistDraft();
    if(c) c.classList.remove('vx-open');
  }
  function saveComposer(){
    var zh=el('vx-quick-reply-composer-input');
    var en=el('vx-quick-reply-composer-input-en');
    if(!zh) return;
    if(addReplyPair(zh.value, en ? en.value : '')){
      zh.value='';
      if(en) en.value='';
      state.draft.composerZh='';
      state.draft.composerEn='';
      persistDraft();
      try{ zh.focus(); }catch(e){}
    }
  }
  function openModal(){
    var m=el('vx-quick-reply-modal');
    if(!m) return;
    ensureMounted();
    if(state.draft.edit && state.draft.edit.index>=0 && state.draft.edit.index<state.list.length){
      state.editingIndex=state.draft.edit.index;
      state.editZh=state.draft.edit.zh;
      state.editEn=state.draft.edit.en;
    }else{
      state.editingIndex=-1;
      state.editZh='';
      state.editEn='';
      state.draft.edit=null;
    }
    var zh=el('vx-quick-reply-new');
    var en=el('vx-quick-reply-new-en');
    if(zh) zh.value=state.draft.newZh || '';
    if(en) en.value=state.draft.newEn || '';
    m.classList.add('vx-open');
    renderModal();
    setTimeout(function(){
      if(state.editingIndex>=0){
        var editZh=document.querySelector('#vx-quick-reply-items [data-role="edit-zh"]');
        if(editZh) return;
      }
      var ni=el('vx-quick-reply-new');
      if(ni) ni.focus();
    }, 40);
  }
  function closeModal(){
    var m=el('vx-quick-reply-modal');
    if(!m) return;
    if(state.resetArmed){
      state.resetArmed=false;
      if(state.resetTimer){ clearTimeout(state.resetTimer); state.resetTimer=null; }
      var rb=el('vx-quick-reply-reset');
      if(rb){ rb.classList.remove('vx-armed'); rb.textContent='恢复默认'; }
    }
    if(state.editingIndex>=0){
      state.draft.edit={ index:state.editingIndex, zh:state.editZh, en:state.editEn };
    }else{
      state.draft.edit=null;
    }
    var zh=el('vx-quick-reply-new');
    var en=el('vx-quick-reply-new-en');
    state.draft.newZh=zh ? zh.value : '';
    state.draft.newEn=en ? en.value : '';
    state.editingIndex=-1;
    state.editZh='';
    state.editEn='';
    persistDraft();
    m.classList.remove('vx-open');
  }

  /* ---------------- 恢复默认（二次确认） ---------------- */
  function resetDefaults(){
    state.list=DEFAULTS.map(clonePair);
    state.editingIndex=-1;
    state.editZh='';
    state.editEn='';
    state.draft.edit=null;
    persistList();
    persistDraft();
    renderBar();
    renderModal();
    notify('已恢复默认快捷语');
  }
  function onResetClick(){
    var btn=el('vx-quick-reply-reset');
    if(!btn) return;
    if(state.resetArmed){
      if(state.resetTimer){ clearTimeout(state.resetTimer); state.resetTimer=null; }
      state.resetArmed=false;
      btn.classList.remove('vx-armed');
      btn.textContent='恢复默认';
      resetDefaults();
      return;
    }
    state.resetArmed=true;
    btn.classList.add('vx-armed');
    btn.textContent='确认恢复默认？';
    state.resetTimer=setTimeout(function(){
      state.resetArmed=false;
      btn.classList.remove('vx-armed');
      btn.textContent='恢复默认';
    },3000);
  }

  /* ---------------- 聊天区高度自适应 ----------------
   * 原页面 .conv 固定 calc(100% - 223px)，快捷语栏/引用条/对方输入状态条占位后会把「发送/清空」
   * 挤出可视区并被 .container-mailbox 的 overflow:hidden 裁掉。这里按实际占位重算会话区高度。 */
  var fitTimer=null;
  function fitChatColumn(){
    var chat=document.querySelector('#chat_panel .chat');
    if(!chat) return;
    if(chat.clientHeight<200) return; /* 面板未展开 */
    var conv=chat.querySelector('.conv');
    var title=chat.querySelector('.title');
    var write=chat.querySelector('.write');
    var bar=el('vx-quick-reply-bar');
    var qbar=el('vx-quote-bar');
    var tbar=el('vx-typing-bar');
    if(!conv||!title||!write) return;
    var used=title.offsetHeight + (bar?bar.offsetHeight:0) + (qbar?qbar.offsetHeight:0) + (tbar?tbar.offsetHeight:0);
    var writeH=write.offsetHeight;
    var btn=el('send-btn');
    if(btn){
      var wr=write.getBoundingClientRect();
      var br=btn.getBoundingClientRect();
      if(br.height>0) writeH=Math.max(writeH, Math.round(br.bottom-wr.top)+6);
    }
    used+=writeH;
    var h=chat.clientHeight-used;
    if(h<100) h=100;
    if(Math.abs(conv.offsetHeight-h)>1) conv.style.height=h+'px';
  }
  function scheduleFit(){
    if(fitTimer){ clearTimeout(fitTimer); fitTimer=null; }
    fitTimer=setTimeout(function(){ fitTimer=null; fitChatColumn(); },30);
    setTimeout(fitChatColumn, 350);
  }

  /* ---------------- 事件绑定 ---------------- */
  function onChipClick(e){
    var target=e.target;
    var chip=null;
    while(target && target!==this){
      if(target.classList && target.classList.contains('vx-qr-chip')){ chip=target; break; }
      target=target.parentNode;
    }
    if(!chip) return;
    var index=parseInt(chip.getAttribute('data-index'),10);
    if(isNaN(index) || index<0 || index>=state.list.length) return;
    var item=state.list[index];
    if(e.shiftKey){ setSendText(item.zh); return; }
    if(item.en){
      setSendText(item.en);
    }else{
      setSendText(item.zh);
      notify('该快捷语缺少英文，已填入中文；请在「快捷回复设置」中补充英文');
    }
  }

  function bind(){
    var list=el('vx-quick-reply-list');
    var modal=el('vx-quick-reply-modal');
    var items=el('vx-quick-reply-items');

    if(list) list.addEventListener('click', onChipClick);

    var addToggle=el('vx-quick-reply-add-toggle');
    if(addToggle) addToggle.addEventListener('click', function(e){ e.preventDefault(); openComposer(); });

    var editBtn=el('vx-quick-reply-edit');
    if(editBtn) editBtn.addEventListener('click', function(e){ e.preventDefault(); openModal(); });

    var composerSave=el('vx-quick-reply-composer-save');
    if(composerSave) composerSave.addEventListener('click', saveComposer);
    var composerCancel=el('vx-quick-reply-composer-cancel');
    if(composerCancel) composerCancel.addEventListener('click', closeComposer);
    var composerZh=el('vx-quick-reply-composer-input');
    var composerEn=el('vx-quick-reply-composer-input-en');
    if(composerZh){
      composerZh.addEventListener('input', function(){ state.draft.composerZh=this.value; persistDraft(); });
      composerZh.addEventListener('keydown', function(e){
        if(e.keyCode===13){
          e.preventDefault();
          var en=el('vx-quick-reply-composer-input-en');
          if(en && !normalizeEn(en.value)){ try{ en.focus(); }catch(err){} return; }
          saveComposer();
        }else if(e.keyCode===27){ e.preventDefault(); e.stopPropagation(); closeComposer(); }
      });
    }
    if(composerEn){
      composerEn.addEventListener('input', function(){ state.draft.composerEn=this.value; persistDraft(); });
      composerEn.addEventListener('keydown', function(e){
        if(e.keyCode===13){ e.preventDefault(); saveComposer(); }
        else if(e.keyCode===27){ e.preventDefault(); e.stopPropagation(); closeComposer(); }
      });
    }

    if(modal){
      modal.addEventListener('click', function(e){
        if(e.target===modal){ e.stopPropagation(); }
      });
      var closeBtn=el('vx-quick-reply-close');
      if(closeBtn) closeBtn.addEventListener('click', closeModal);
      var doneBtn=el('vx-quick-reply-done');
      if(doneBtn) doneBtn.addEventListener('click', closeModal);
      var resetBtn=el('vx-quick-reply-reset');
      if(resetBtn) resetBtn.addEventListener('click', onResetClick);

      var newZh=el('vx-quick-reply-new');
      var newEn=el('vx-quick-reply-new-en');
      var addBtn=el('vx-quick-reply-add');
      if(addBtn) addBtn.addEventListener('click', function(){
        if(addReplyPair(newZh ? newZh.value : '', newEn ? newEn.value : '')){
          if(newZh){ newZh.value=''; newZh.focus(); }
          if(newEn) newEn.value='';
          state.draft.newZh='';
          state.draft.newEn='';
          persistDraft();
        }
      });
      if(newZh){
        newZh.addEventListener('input', function(){ state.draft.newZh=this.value; persistDraft(); });
        newZh.addEventListener('keydown', function(e){
          if(e.keyCode===13){
            e.preventDefault();
            if(newEn && !normalizeEn(newEn.value)){ try{ newEn.focus(); }catch(err){} return; }
            addBtn && addBtn.click();
          }else if(e.keyCode===27){ e.preventDefault(); closeModal(); }
        });
      }
      if(newEn){
        newEn.addEventListener('input', function(){ state.draft.newEn=this.value; persistDraft(); });
        newEn.addEventListener('keydown', function(e){
          if(e.keyCode===13){ e.preventDefault(); addBtn && addBtn.click(); }
          else if(e.keyCode===27){ e.preventDefault(); closeModal(); }
        });
      }
    }

    if(items){
      items.addEventListener('click', function(e){
        var btn=e.target;
        while(btn && btn!==items){
          if(btn.getAttribute && btn.getAttribute('data-act')) break;
          btn=btn.parentNode;
        }
        if(!btn || btn===items) return;
        var act=btn.getAttribute('data-act');
        var row=btn.parentNode;
        while(row && row!==items && !(row.getAttribute && row.getAttribute('data-index')!==null)){ row=row.parentNode; }
        var index=row && row.getAttribute ? parseInt(row.getAttribute('data-index'),10) : NaN;
        if(act==='edit') startEdit(index);
        else if(act==='del') removeReply(index);
        else if(act==='save-edit') saveEdit();
        else if(act==='cancel-edit') cancelEdit();
      });
      items.addEventListener('input', function(e){
        var role=e.target && e.target.getAttribute ? e.target.getAttribute('data-role') : '';
        if(role==='edit-zh'){ state.editZh=e.target.value; persistDraft(); }
        else if(role==='edit-en'){ state.editEn=e.target.value; persistDraft(); }
      });
      items.addEventListener('keydown', function(e){
        var role=e.target && e.target.getAttribute ? e.target.getAttribute('data-role') : '';
        if(role!=='edit-zh' && role!=='edit-en') return;
        if(e.keyCode===13){
          e.preventDefault();
          if(role==='edit-zh'){
            var en=items.querySelector('[data-role="edit-en"]');
            if(en){ try{ en.focus(); }catch(err){} }
            return;
          }
          saveEdit();
        }else if(e.keyCode===27){ e.preventDefault(); e.stopPropagation(); cancelEdit(); }
      });
    }

    document.addEventListener('keydown', function(e){
      if(e.keyCode!==27) return;
      var m=el('vx-quick-reply-modal');
      if(m && m.classList.contains('vx-open')){ closeModal(); return; }
      var c=el('vx-quick-reply-composer');
      if(c && c.classList.contains('vx-open')) closeComposer();
    });
  }

  /* ---------------- 初始化 ---------------- */
  function init(){
    state.list=loadList();
    state.draft=loadDraft();
    ensureMounted();
    bind();
    renderBar();
    renderModal();
    /* 供 typing 状态条显示/隐藏时重算会话区高度 */
    window.vxQuickReplyFit=scheduleFit;
    var panel=el('chat_panel');
    if(panel && window.MutationObserver){
      try{
        new MutationObserver(scheduleFit).observe(panel,{attributes:true,attributeFilter:['style','class']});
      }catch(e){}
    }
    window.addEventListener('resize', scheduleFit);
    scheduleFit();
  }

  if(document.readyState==='loading'){
    document.addEventListener('DOMContentLoaded', init);
  }else{
    init();
  }
})();
</script>

<script id="vx-chat-enter-send">
(function(){
  function bind(){
    var ta = document.getElementById('send-textarea');
    if(!ta || ta.getAttribute('data-vx-enter')) return;
    ta.setAttribute('data-vx-enter','1');
    ta.addEventListener('keydown', function(e){
      if(e.keyCode === 13 && !e.shiftKey){
        e.preventDefault();
        if(typeof sendMsg === 'function') sendMsg('text');
      }
    });
  }
  if(document.readyState === 'loading'){ document.addEventListener('DOMContentLoaded', bind); } else { bind(); }
  var vxTimer = setInterval(function(){
    bind();
    var ta = document.getElementById('send-textarea');
    if(ta && ta.getAttribute('data-vx-enter')){ clearInterval(vxTimer); }
  }, 1000);
})();
</script>
<script id="vx-chat-features-js">
/* ===================== 会话增强：已读状态 / 引用回复 / 撤回 =====================
 * 后端契约（字段缺失时按默认处理，兼容旧响应）：
 *  - list/send 消息字段：read_status(0未读/1已读)、quote_id、quote_content、delete_status(-1=已撤回)
 *  - readstatus.action?token=&partyid= 返回 {code:"0", data:[{id, read_status, delete_status}, ...]}
 *  - 撤回沿用 deleteOnlineChatMessage.action，后端会同时把 read_status 重置为 0
 */
(function(){
  'use strict';

  var READ_POLL_MS = 9000;
  var quote = { id: '', content: '' };
  var readBusy = false;
  var readLast = 0;

  function byId(id){ return document.getElementById(String(id)); }
  function str(v){ return (v === null || v === undefined) ? '' : String(v); }
  function escHtml(s){
    return str(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;')
                 .replace(/"/g,'&quot;').replace(/'/g,'&#39;');
  }
  function trimText(txt, max){
    var t = str(txt).replace(/\s+/g,' ').trim();
    if(t.length > max){ t = t.slice(0, max) + '…'; }
    return t;
  }
  function isOwn(m){ return str(m.send_receive) === 'receive'; }
  function isRecalled(m){ return str(m.delete_status) === '-1'; }

  /* ---------------- 已读状态 ---------------- */
  function setReadTag($li, value){
    var read = str(value) === '1';
    var $tag = $li.children('.vx-read-tag');
    if(!$tag.length){ $tag = $('<span class="vx-read-tag"></span>'); $li.append($tag); }
    $tag.text(read ? '已读' : '未读');
    $tag.removeClass('vx-read-yes vx-read-no').addClass(read ? 'vx-read-yes' : 'vx-read-no');
    $li.attr('data-vx-read', read ? '1' : '0');
  }
  function removeReadTag($li){
    $li.children('.vx-read-tag').remove();
    $li.removeAttr('data-vx-read');
  }

  /* ---------------- 撤回状态 ---------------- */
  function setRecalledTag($li){
    $li.attr('data-vx-recalled', '1');
    $li.addClass('color-gray');
    if(!$li.children('.vx-recalled-tag').length){
      $li.append('<span class="vx-recalled-tag">已撤回</span>');
    }
    removeReadTag($li);
    $li.children('.vx-msg-actions').remove();
  }

  /* ---------------- 引用块 ---------------- */
  function decorateQuote($el, $bubble, content){
    var shown = trimText(content, 140);
    if($bubble.is('p')){
      var $q = $bubble.children('.vx-quote-block');
      if($q.length){
        $q.find('.vx-quote-text').text(shown);
      }else{
        $bubble.prepend('<span class="vx-quote-block"><span class="vx-quote-text">' + escHtml(shown) + '</span></span>');
      }
    }else{
      var $out = $el.children('.vx-quote-outside');
      var html = '<div class="vx-quote-outside"><span class="vx-quote-text">' + escHtml(shown) + '</span></div>';
      if($out.length){ $out.replaceWith(html); }else{ $bubble.before(html); }
    }
  }
  function removeQuoteBlocks($el){
    $el.find('.vx-quote-block').remove();
    $el.find('.vx-quote-outside').remove();
  }

  /* ---------------- 悬停操作按钮（引用 / 撤回） ---------------- */
  function ensureActions($li, own, recalled){
    if(recalled){ $li.children('.vx-msg-actions').remove(); return; }
    var $acts = $li.children('.vx-msg-actions');
    if(!$acts.length){
      $acts = $('<span class="vx-msg-actions"></span>');
      $('<button type="button" class="vx-msg-act vx-msg-act-quote" title="引用回复">引用</button>').appendTo($acts);
      $li.append($acts);
    }
    /* 引用旁边新增「复制」按钮：复制该条消息原文（幂等补挂） */
    if(!$acts.children('.vx-msg-act-copy').length){
      var $copyBtn=$('<button type="button" class="vx-msg-act vx-msg-act-copy" title="复制原文">复制</button>');
      var $quoteBtn=$acts.children('.vx-msg-act-quote');
      if($quoteBtn.length){ $copyBtn.insertAfter($quoteBtn); }else{ $acts.append($copyBtn); }
    }
    var $recall = $acts.children('.vx-msg-act-recall');
    if(own && !$recall.length){
      $('<button type="button" class="vx-msg-act vx-msg-act-recall" title="撤回该消息">撤回</button>').appendTo($acts);
    }else if(!own && $recall.length){
      $recall.remove();
    }
  }

  /* ---------------- 单条消息装饰（幂等） ---------------- */
  function decorateOne(m){
    if(!m || m.id === undefined || m.id === null || m.id === ''){ return; }
    var el = byId(m.id);
    if(!el){ return; }
    var $el = $(el);
    var $bubble = $el.find('.ballon').first();
    if(!$bubble.length){ return; }
    var $li = $bubble.closest('li');
    if(!$li.length){ return; }

    var own = isOwn(m) || $li.hasClass('right-msg');
    var recalled = isRecalled(m);

    $li.addClass('vx-msg-row');
    if(own){ $li.addClass('vx-msg-own').removeClass('vx-msg-other'); }
    else { $li.addClass('vx-msg-other').removeClass('vx-msg-own'); }
    $li.attr('data-vx-mid', str(m.id));

    var qc = str(m.quote_content);
    if(qc){ decorateQuote($el, $bubble, qc); }
    else { removeQuoteBlocks($el); }

    if(recalled){
      setRecalledTag($li);
      ensureActions($li, own, true);
    }else if(own){
      setReadTag($li, m.read_status);
      ensureActions($li, true, false);
    }else{
      removeReadTag($li);
      ensureActions($li, false, false);
    }

    /* 引用按钮需要的内容原文（图片按 [图片] 处理） */
    var qtext = (str(m.type) === 'img') ? '[图片]' : str(m.content);
    $li.attr('data-vx-content', qtext);
    /* 复制按钮使用接口返回的原始 content（未翻译、未解码、未拼接引用块）；图片消息不显示复制 */
    $li.attr('data-vx-raw', str(m.content));
    $li.attr('data-vx-type', str(m.type));
    if(str(m.type) === 'img'){ $li.children('.vx-msg-actions').children('.vx-msg-act-copy').remove(); }
  }

  function decorateMessages(list){
    if(!list || !list.length){ return; }
    for(var i = 0; i < list.length; i++){
      try{ decorateOne(list[i]); }catch(e){}
    }
  }

  /* ---------------- 引用条 ---------------- */
  function setQuote(mid, content){
    quote.id = str(mid);
    quote.content = str(content);
    var bar = byId('vx-quote-bar');
    if(!bar){ return; }
    var txt = bar.querySelector('.vx-quote-bar-text');
    if(txt){ txt.textContent = trimText(quote.content, 60) || '（无内容）'; }
    bar.classList.add('vx-on');
  }
  function clearQuote(){
    quote.id = '';
    quote.content = '';
    var bar = byId('vx-quote-bar');
    if(bar){
      bar.classList.remove('vx-on');
      var txt = bar.querySelector('.vx-quote-bar-text');
      if(txt){ txt.textContent = ''; }
    }
  }

  /* ---------------- 已读状态定时刷新 ---------------- */
  function applyReadStatus(list){
    if(!list || !list.length){ return; }
    for(var i = 0; i < list.length; i++){
      var r = list[i];
      if(!r || r.id === undefined || r.id === null){ continue; }
      var el = byId(r.id);
      if(!el){ continue; }
      var $li = $(el).find('li.right-msg').first();
      if(!$li.length){ continue; }
      if(str(r.delete_status) === '-1'){
        setRecalledTag($li);
      }else{
        setReadTag($li, r.read_status);
        if($li.hasClass('color-gray')){
          $li.removeClass('color-gray');
          $li.children('.vx-recalled-tag').remove();
          $li.removeAttr('data-vx-recalled');
        }
      }
    }
  }

  function refreshReadStatus(force){
    if(readBusy){ return; }
    var token = $('#chat_token').val();
    var partyid = $('#partyid').val();
    if(!token || !partyid){ return; }
    var panel = byId('chat_panel');
    if(panel && panel.style && panel.style.display === 'none'){ return; }
    var now = new Date().getTime();
    if(!force && now - readLast < 3000){ return; }
    readLast = now;
    readBusy = true;
    $.ajax({
      type: 'GET',
      data: { token: token, partyid: partyid },
      url: '<%=basePath%>public/newAdminOnlineChatAction!readstatus.action',
      success: function(data){
        var res = null;
        try{ res = (typeof data === 'string') ? $.parseJSON(data) : data; }catch(e){ res = null; }
        if(res && (res.code == 0 || res.code === '0') && res.data && res.data.length){
          applyReadStatus(res.data);
        }
      },
      complete: function(){ readBusy = false; },
      error: function(){ readBusy = false; }
    });
  }

  /* ---------------- 轻提示 ---------------- */
  function toast(msg){
    try{
      if(typeof window.swal === 'function'){ setTimeout(function(){ window.swal(msg); }, 250); }
    }catch(e){}
  }

  /* ---------------- 事件绑定 ---------------- */
  function bind(){
    var $doc = $(document);

    /* 引用按钮 */
    $doc.on('click', '.vx-msg-act-quote', function(e){
      e.preventDefault();
      e.stopPropagation();
      var $li = $(this).closest('li');
      var mid = $li.attr('data-vx-mid');
      if(!mid){ return; }
      setQuote(mid, $li.attr('data-vx-content') || '');
      var ta = byId('send-textarea');
      if(ta){ try{ ta.focus(); }catch(e){} }
    });

    /* 撤回按钮（客服自己发送、未撤回的消息） */
    $doc.on('click', '.vx-msg-act-recall', function(e){
      e.preventDefault();
      e.stopPropagation();
      var $li = $(this).closest('li');
      var mid = $li.attr('data-vx-mid');
      if(!mid || $li.hasClass('color-gray')){ return; }
      function doRecall(){
        $.ajax({
          type: 'GET',
          data: { message_id: mid, token: $('#chat_token').val() },
          url: '<%=basePath%>public/newAdminOnlineChatAction!deleteOnlineChatMessage.action',
          success: function(data){
            var res = null;
            try{ res = (typeof data === 'string') ? $.parseJSON(data) : data; }catch(e){ res = null; }
            if(res && (res.code == 0 || res.code === '0')){
              if(typeof vxOnRecalled === 'function'){ vxOnRecalled($li); }
              toast('已撤回！');
              if(typeof vxRefreshReadSoon === 'function'){ vxRefreshReadSoon(); }
            }else{
              toast((res && res.msg) ? res.msg : '撤回失败');
            }
          },
          error: function(){ toast('撤回失败，请稍后重试'); }
        });
      }
      if(typeof window.swal === 'function'){
        window.swal({
          title: '是否确认撤回?',
          text: '撤回后该消息将显示为已撤回',
          type: 'warning',
          showCancelButton: true,
          confirmButtonColor: '#DD6B55',
          confirmButtonText: '确认',
          cancelButtonText: '取消'
        }, function(isConfirm){ if(isConfirm){ doRecall(); } });
      }else if(window.confirm('是否确认撤回?')){
        doRecall();
      }
    });

    /* 取消引用 */
    $doc.on('click', '#vx-quote-cancel', function(e){
      e.preventDefault();
      e.stopPropagation();
      clearQuote();
    });

    /* 切换会话时清空引用条 */
    if(typeof window.clearChatList === 'function'){
      var origClearChatList = window.clearChatList;
      window.clearChatList = function(){
        try{ clearQuote(); }catch(e){}
        return origClearChatList.apply(this, arguments);
      };
    }

    setInterval(function(){ refreshReadStatus(false); }, READ_POLL_MS);
    setTimeout(function(){ refreshReadStatus(true); }, 1500);
  }

  /* 暴露给页面既有逻辑（sendMsg / 右键撤回）调用 */
  window.vxDecorateMessages = decorateMessages;
  window.vxQuoteGetId = function(){ return quote.id; };
  window.vxQuoteGetContent = function(){ return quote.content; };
  window.vxQuoteClear = clearQuote;
  window.vxQuoteSet = setQuote;
  window.vxRefreshReadSoon = function(){ setTimeout(function(){ refreshReadStatus(true); }, 1200); };
  window.vxOnRecalled = function($li){
    try{
      if(!$li || !$li.length){ return; }
      setRecalledTag($li);
      ensureActions($li, true, true);
    }catch(e){}
  };

  if(document.readyState === 'loading'){
    document.addEventListener('DOMContentLoaded', bind);
  }else{
    bind();
  }
})();
</script>
<style id="vx-task4-css">
/* ===================== task4：快捷语中英对照 / 消息翻译 / 对方输入状态 ===================== */
#vx-typing-bar{display:none;align-items:center;gap:10px;margin:0 20px 6px;padding:6px 10px;background:#fff8e6;border:1px solid #f5d98b;border-left:3px solid #f0a020;border-radius:6px;font-size:12px;color:#7a5a00;box-sizing:border-box}
#vx-typing-bar.vx-on{display:flex}
#vx-typing-bar .vx-typing-label{flex:0 0 auto;font-weight:600;color:#8a6100}
#vx-typing-bar .vx-typing-dots{display:inline-block;margin-left:1px}
#vx-typing-bar .vx-typing-dots i{display:inline-block;font-style:normal;animation:vxTypingBlink 1.2s infinite}
#vx-typing-bar .vx-typing-dots i:nth-child(2){animation-delay:.2s}
#vx-typing-bar .vx-typing-dots i:nth-child(3){animation-delay:.4s}
@keyframes vxTypingBlink{0%,60%,100%{opacity:.2}30%{opacity:1}}
#vx-typing-bar .vx-typing-draft{flex:1 1 auto;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;color:#8a6d1f}
.vx-qr-textwrap{flex:1 1 auto;min-width:0;display:block}
.vx-qr-item .vx-qr-zh{display:block;color:#24292f;font-size:13px;line-height:1.55;word-break:break-all;white-space:pre-wrap}
.vx-qr-item .vx-qr-text-en{display:block;color:#8a95a1;font-size:12px;line-height:1.5;margin-top:2px;word-break:break-all;font-style:italic;white-space:pre-wrap}
.vx-qr-item .vx-qr-text-en.vx-qr-missing{color:#d46b6b;font-style:normal}
.vx-qr-editrow.vx-qr-editrow-pair{flex-wrap:wrap}
.vx-qr-editrow.vx-qr-editrow-pair input{flex:1 1 45%}
.vx-trans{display:block;margin:3px 0 0;padding:3px 8px 4px;border-left:2px solid #c7d2de;background:#f7f9fb;border-radius:3px;font-size:12px;line-height:17px;color:#8a919c;text-align:left;max-width:80%;box-sizing:border-box}
.right-msg .vx-trans{margin-left:auto}
.vx-trans .vx-trans-head{display:flex;align-items:center;gap:6px;color:#98a2ad;font-size:11px;line-height:15px}
.vx-trans .vx-trans-label{flex:0 0 auto}
.vx-trans .vx-trans-refresh{border:0;background:transparent;color:#1890ff;font-size:12px;line-height:15px;cursor:pointer;padding:0 2px;outline:none}
.vx-trans .vx-trans-refresh:hover{text-decoration:underline}
.vx-trans .vx-trans-text{font-style:italic;color:#7d8894;margin-top:1px;max-height:34px;overflow:hidden;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;cursor:pointer;word-break:break-word}
.vx-trans.vx-trans-open .vx-trans-text{max-height:none;-webkit-line-clamp:unset;display:block}
.vx-trans.vx-trans-loading .vx-trans-text{color:#a8b0ba}
.vx-trans.vx-trans-error .vx-trans-label{color:#d46b6b}
</style>
<script id="vx-chat-translate-typing-js">
/* ===================== 消息自动翻译（多语种 / 中文方向自动判断）+ 刷新 / 对方输入状态 + 草稿 =====================
 * 翻译：POST /realtime/translate {target, texts:[...]} → {translations:{原文:译文}, langs:{原文:语言代码}}
 *   方向规则（每条消息独立判断）：
 *     - 中文（langs 以 zh 开头，如 zh/zh-CN/zh-TW/zh-Hans）→ target=en，标签「中文→EN」；
 *     - 其它所有语言（含英语 de/pl/en/cs/sk/hu/ro/hr/sl/sr/bg/fr/...）→ target=zh-CN，
 *       标签「<源语言中文名>→中文」，如「德语→中文」「波兰语→中文」「英语→中文」。
 *   先按字符集做本地 routing（含汉字且无假名/韩文 → 中文），服务端 langs 与 routing 不一致时自动重试纠正。
 *   异步、批量、按消息 id+原文+目标语言缓存；老消息/撤回消息/图片不翻译；引用块文本不计入正文。
 * 输入状态：GET public/newAdminOnlineChatAction!typing.action?token=&partyid= 2.5s 轮询
 *   - typing=true → 显示 “对方正在输入…” + 草稿（中文）；typing=false → 隐藏；无会话/无 token 不轮询。
 */
(function(){
  'use strict';

  var TRANS_URL='/realtime/translate';
  var TARGET_EN='en';
  var TARGET_ZH='zh-CN';
  var SCAN_DEBOUNCE=260;

  /* 语言代码 → 中文名（zh-* 归一为中文；中欧语种已补齐） */
  var LANG_NAMES={
    'zh':'中文','zh-cn':'中文','zh-tw':'中文','zh-hans':'中文','zh-hant':'中文','yue':'粤语',
    'en':'英语','pl':'波兰语','de':'德语','de-at':'德语','de-ch':'德语',
    'cs':'捷克语','sk':'斯洛伐克语','hu':'匈牙利语','ro':'罗马尼亚语','hr':'克罗地亚语',
    'sl':'斯洛文尼亚语','sr':'塞尔维亚语','bg':'保加利亚语','bs':'波斯尼亚语','mk':'马其顿语',
    'fr':'法语','it':'意大利语','es':'西班牙语','pt':'葡萄牙语','nl':'荷兰语',
    'da':'丹麦语','sv':'瑞典语','no':'挪威语','nb':'挪威语','nn':'挪威语','fi':'芬兰语',
    'ru':'俄语','uk':'乌克兰语','be':'白俄罗斯语','tr':'土耳其语','ja':'日语','ko':'韩语',
    'vi':'越南语','th':'泰语','ar':'阿拉伯语','he':'希伯来语','id':'印尼语','ms':'马来语',
    'hi':'印地语','el':'希腊语','fa':'波斯语','lt':'立陶宛语','lv':'拉脱维亚语','et':'爱沙尼亚语',
    'ca':'加泰罗尼亚语','eu':'巴斯克语','gl':'加利西亚语','sq':'阿尔巴尼亚语','az':'阿塞拜疆语',
    'ka':'格鲁吉亚语','hy':'亚美尼亚语','kk':'哈萨克语','uz':'乌兹别克语','tl':'菲律宾语','sw':'斯瓦希里语'
  };
  function langName(code){
    if(!code) return '';
    var k=String(code).toLowerCase();
    if(LANG_NAMES[k]) return LANG_NAMES[k];
    var base=k.split('-')[0];
    if(LANG_NAMES[base]) return LANG_NAMES[base];
    return String(code);
  }
  function isZhLang(code){
    if(!code) return false;
    return String(code).toLowerCase().split('-')[0] === 'zh';
  }
  /* 本地 routing 提示：含汉字且不含日文假名/韩文 → 视为中文；其余交给服务端 langs 判断并自动纠正 */
  function isLikelyChinese(text){
    return /[\u4E00-\u9FFF\u3400-\u4DBF]/.test(text) && !/[\u3040-\u30FF\uAC00-\uD7AF]/.test(text);
  }
  function targetFor(text){ return isLikelyChinese(text) ? TARGET_EN : TARGET_ZH; }
  function norm(s){ return String(s==null?'':s).replace(/\s+/g,' ').trim(); }

  var CACHE = {};  /* mid -> {text, target, status:'loading|done|error|skip', trans, lang} */
  var queue = [];
  var flushTimer = null;
  var scanTimer = null;

  function $(sel){ return window.jQuery ? window.jQuery(sel) : null; }
  function getConv(){ return document.querySelector('.conv'); }

  /* 读取消息气泡正文（去掉引用块文本；图片/撤回/空内容返回 null） */
  function readBubble($div){
    if(!$div || !$div.length) return null;
    var $bubble=$div.find('.ballon').first();
    if(!$bubble.length) return null;
    if($bubble.is('img')) return null;
    var $li=$bubble.closest('li');
    if(!$li.length) return null;
    if($li.hasClass('color-gray') || $li.attr('data-vx-recalled')==='1') return null;
    var full=norm($bubble.text());
    if(!full) return null;
    var $qb=$bubble.find('.vx-quote-block');
    if($qb.length){
      var q=norm($qb.text());
      if(q && full.indexOf(q)===0){ full=norm(full.slice(q.length)); }
    }
    if(!full) return null;
    return { li:$li, bubble:$bubble, text:full };
  }
  function readContentByMid(mid){
    if(!mid) return null;
    var el=document.getElementById(String(mid));
    if(!el) return null;
    return readBubble($(el));
  }
  function needTranslate(text){
    return !!(text && text.length >= 2);
  }

  function postTranslate(texts, target, cb){
    var done=false;
    function finish(ok, res){
      if(done) return;
      done=true;
      cb(ok, res);
    }
    var timer=setTimeout(function(){ finish(false, null); }, 12000);
    try{
      fetch(TRANS_URL, {
        method:'POST',
        headers:{'Content-Type':'application/json'},
        body:JSON.stringify({ target:target, texts:texts })
      }).then(function(r){ return r.json(); }).then(function(res){
        clearTimeout(timer);
        if(res && (res.code==='0' || res.code===0)){ finish(true, res); }
        else { finish(false, null); }
      }).catch(function(){ clearTimeout(timer); finish(false, null); });
    }catch(e){ clearTimeout(timer); finish(false, null); }
  }

  function enqueue(mid, text, target){
    for(var i=0;i<queue.length;i++){
      if(queue[i].mid===mid){
        if(queue[i].text===text && queue[i].target===target) return;
        queue.splice(i,1);
        break;
      }
    }
    queue.push({ mid:mid, text:text, target:target });
    if(!flushTimer) flushTimer=setTimeout(flush, 420);
  }

  /* 将一次接口结果应用到某批消息；routing 与 langs 不一致时自动换目标语言重试一次 */
  function applyTextResult(target, text, mids, ok, res){
    var tr=ok ? ((res.translations || {})[text] || '') : '';
    var lg=ok ? ((res.langs || {})[text] || '') : '';
    var zh=isZhLang(lg);
    for(var i=0;i<mids.length;i++){
      var mid=mids[i];
      var cur=CACHE[mid];
      if(!cur || cur.text!==text) continue;
      if(!ok){ CACHE[mid]={ text:text, target:target, status:'error' }; continue; }
      if(target===TARGET_EN && lg && !zh){
        CACHE[mid]={ text:text, target:TARGET_ZH, status:'loading' };
        enqueue(mid, text, TARGET_ZH);
        continue;
      }
      if(target===TARGET_ZH && zh){
        CACHE[mid]={ text:text, target:TARGET_EN, status:'loading' };
        enqueue(mid, text, TARGET_EN);
        continue;
      }
      if(target===TARGET_EN && zh){
        /* 中文→EN：译文与原文相同视为无有效英文译文，隐藏 */
        if(tr && norm(tr)!==norm(text)){ CACHE[mid]={ text:text, target:target, status:'done', trans:tr, lang:lg }; }
        else { CACHE[mid]={ text:text, target:target, status:'skip', lang:lg }; }
      }else{
        /* 外语→中文：只要有译文就展示（英语消息也展示「英语→中文」） */
        if(tr){ CACHE[mid]={ text:text, target:target, status:'done', trans:tr, lang:lg }; }
        else { CACHE[mid]={ text:text, target:target, status:'skip', lang:lg }; }
      }
    }
  }

  function flush(){
    flushTimer=null;
    var batch=queue.splice(0, 24);
    if(!batch.length) return;
    var groups={};
    for(var i=0;i<batch.length;i++){
      var b=batch[i];
      if(!CACHE[b.mid] || CACHE[b.mid].text!==b.text || CACHE[b.mid].target!==b.target){
        CACHE[b.mid]={ text:b.text, target:b.target, status:'loading' };
      }
      var g=groups[b.target];
      if(!g){ g=groups[b.target]={ texts:[], byText:{} }; }
      if(!g.byText[b.text]){ g.byText[b.text]=[]; g.texts.push(b.text); }
      g.byText[b.text].push(b.mid);
    }
    var targets=Object.keys(groups);
    var remaining=targets.length;
    function afterAll(){
      scan();
      if(queue.length){ flushTimer=setTimeout(flush, 200); }
    }
    if(!remaining){ afterAll(); return; }
    for(var t=0;t<targets.length;t++){
      (function(target){
        var g=groups[target];
        postTranslate(g.texts, target, function(ok, res){
          for(var k=0;k<g.texts.length;k++){
            var txt=g.texts[k];
            applyTextResult(target, txt, g.byText[txt], ok, res);
          }
          remaining--;
          if(remaining===0) afterAll();
        });
      })(targets[t]);
    }
  }

  function removeTrans($div){
    $div.find('.vx-trans').remove();
  }

  function labelFor(cache){
    if(cache.status==='loading') return '翻译中…';
    if(cache.status==='error') return '翻译失败';
    if(cache.status!=='done') return '';
    var src=langName(cache.lang);
    if(cache.target===TARGET_EN){ return '译 · '+(src||'中文')+'→EN'; }
    return '译 · '+(src||'自动')+'→中文';
  }

  function renderTrans($div, info, cache){
    var $li=info.li;
    var $trans=$li.children('.vx-trans');
    if(!$trans.length){
      $trans=$('<div class="vx-trans"></div>');
      var $head=$('<div class="vx-trans-head"></div>');
      $head.append('<span class="vx-trans-label"></span>');
      $head.append('<button type="button" class="vx-trans-refresh" title="刷新翻译">↻</button>');
      $trans.append($head);
      $trans.append('<div class="vx-trans-text"></div>');
      info.bubble.after($trans);
    }
    var status=cache.status;
    var label=labelFor(cache);
    var text=(status==='done') ? cache.trans : '';
    var sign=status+'|'+label+'|'+text;
    if($trans.attr('data-vx-sign')!==sign){
      $trans.attr('data-vx-sign', sign);
      $trans.find('.vx-trans-label').text(label);
      $trans.find('.vx-trans-text').text(text);
      $trans.find('.vx-trans-refresh').css('display', (status==='loading') ? 'none' : '');
      $trans.toggleClass('vx-trans-loading', status==='loading');
      $trans.toggleClass('vx-trans-error', status==='error');
    }
  }

  function scan(){
    scanTimer=null;
    if(!window.jQuery) return;
    var conv=getConv();
    if(!conv) return;
    var $conv=$(conv);
    $conv.find('div[id]').each(function(){
      var id=this.id;
      if(!id) return;
      var $div=$(this);
      var info=readBubble($div);
      if(!info){ removeTrans($div); return; }
      var text=info.text;
      if(!needTranslate(text)){ removeTrans($div); return; }
      var target=targetFor(text);
      var cache=CACHE[id];
      if(cache && cache.text===text && cache.target===target){
        if(cache.status==='skip'){ removeTrans($div); return; }
        renderTrans($div, info, cache);
        return;
      }
      CACHE[id]={ text:text, target:target, status:'loading' };
      renderTrans($div, info, CACHE[id]);
      enqueue(id, text, target);
    });
    /* 清理已不存在的消息缓存 */
    try{
      var ids={};
      $conv.find('div[id]').each(function(){ if(this.id) ids[this.id]=1; });
      for(var k in CACHE){ if(!ids[k]) delete CACHE[k]; }
    }catch(e){}
  }
  function scheduleScan(){
    if(scanTimer) return;
    scanTimer=setTimeout(scan, SCAN_DEBOUNCE);
  }

  /* 刷新翻译按钮：清缓存后用对应方向重新请求 */
  if(window.jQuery){
    $(document).on('click', '.vx-trans-refresh', function(e){
      e.preventDefault();
      e.stopPropagation();
      var $trans=$(this).closest('.vx-trans');
      var $li=$trans.closest('li');
      var $div=$li.closest('div[id]');
      var mid=$div.attr('id');
      if(!mid) return;
      var info=readBubble($div);
      if(!info) return;
      var text=info.text;
      var target=targetFor(text);
      CACHE[mid]={ text:text, target:target, status:'loading' };
      renderTrans($div, info, CACHE[mid]);
      postTranslate([text], target, function(ok, res){
        applyTextResult(target, text, [mid], ok, res);
        scan();
      });
    });
    $(document).on('click', '.vx-trans-text', function(e){
      e.preventDefault();
      e.stopPropagation();
      $(this).closest('.vx-trans').toggleClass('vx-trans-open');
    });
  }

  /* DOM 变化 → 自动补翻译（新消息、引用块、撤回标签都会触发） */
  function startObserver(){
    var conv=getConv();
    if(!conv || !window.MutationObserver) return;
    if(conv.getAttribute('data-vx-trans-observed')==='1') return;
    conv.setAttribute('data-vx-trans-observed','1');
    try{
      new MutationObserver(scheduleScan).observe(conv, { childList:true, subtree:true });
    }catch(e){}
  }

  /* ---------------- 对方输入状态 / 草稿 ---------------- */
  var TYPING_POLL_MS=2500;
  var typingBusy=false;
  var typingLastParty='';

  function typingBar(){ return document.getElementById('vx-typing-bar'); }
  function hideTyping(){
    var bar=typingBar();
    if(bar && bar.classList.contains('vx-on')){
      bar.classList.remove('vx-on');
      if(typeof window.vxQuickReplyFit==='function'){ try{ window.vxQuickReplyFit(); }catch(e){} }
    }
  }
  function showTyping(d){
    var bar=typingBar();
    if(!bar) return;
    var draft=norm(d && d.draft_zh ? d.draft_zh : '');
    var draftEl=bar.querySelector('.vx-typing-draft');
    if(draftEl){
      if(draft){
        draftEl.style.display='';
        draftEl.textContent='草稿（中文）：'+draft;
        draftEl.title=draft;
      }else{
        draftEl.style.display='none';
        draftEl.textContent='';
        draftEl.removeAttribute('title');
      }
    }
    var wasOn=bar.classList.contains('vx-on');
    bar.classList.add('vx-on');
    if(!wasOn && typeof window.vxQuickReplyFit==='function'){ try{ window.vxQuickReplyFit(); }catch(e){} }
  }
  function fetchTyping(){
    if(typingBusy) return;
    var $j=window.jQuery;
    if(!$j) return;
    var bar=typingBar();
    if(!bar) return;
    var panel=document.getElementById('chat_panel');
    if(panel && panel.style && panel.style.display==='none'){ hideTyping(); typingLastParty=''; return; }
    var token=$j('#chat_token').val();
    var partyid=$j('#partyid').val();
    if(!token || !partyid){ hideTyping(); typingLastParty=''; return; }
    typingLastParty=String(partyid);
    typingBusy=true;
    $j.ajax({
      type:'GET',
      data:{ token:token, partyid:partyid },
      url:'<%=basePath%>public/newAdminOnlineChatAction!typing.action',
      timeout:8000,
      success:function(data){
        var res=null;
        try{ res=(typeof data==='string') ? $j.parseJSON(data) : data; }catch(e){ res=null; }
        if(String($j('#partyid').val())!==String(partyid)){ hideTyping(); return; }
        var d=res && res.data;
        if(res && (res.code==='0' || res.code===0) && d && d.typing){ showTyping(d); }
        else { hideTyping(); }
      },
      complete:function(){ typingBusy=false; },
      error:function(){ typingBusy=false; hideTyping(); }
    });
  }
  function typingTick(){
    if(!window.jQuery) return;
    var $j=window.jQuery;
    var partyid=String($j('#partyid').val() || '');
    var token=String($j('#chat_token').val() || '');
    if(!partyid || !token){ hideTyping(); typingLastParty=''; return; }
    if(partyid!==typingLastParty){ typingLastParty=partyid; fetchTyping(); return; }
    fetchTyping();
  }

  /* 切换会话时立刻隐藏状态条 */
  if(typeof window.clearChatList==='function'){
    var origClearChatList=window.clearChatList;
    window.clearChatList=function(){
      try{ hideTyping(); typingLastParty=''; }catch(e){}
      return origClearChatList.apply(this, arguments);
    };
  }

  function boot(){
    startObserver();
    scan();
    setInterval(scan, 6000);
    setTimeout(function(){ startObserver(); scan(); }, 1200);
    setInterval(typingTick, TYPING_POLL_MS);
    setTimeout(typingTick, 900);
    window.vxScanTranslations=scan;
    window.vxTranslateCache=CACHE;
    window.vxTypingTick=typingTick;
  }
  if(document.readyState==='loading'){
    document.addEventListener('DOMContentLoaded', boot);
  }else{
    boot();
  }
})();
</script>
<style id="vx-msg-copy-css">
#vx-copy-toast{position:fixed;left:50%;bottom:64px;transform:translateX(-50%) translateY(8px);background:#2b3440;color:#fff;border-radius:8px;padding:8px 16px;font-size:13px;line-height:1.4;z-index:1000001;opacity:0;transition:opacity .18s,transform .18s;pointer-events:none;max-width:70vw;box-sizing:border-box}
#vx-copy-toast.vx-copy-toast-show{opacity:1;transform:translateX(-50%) translateY(0)}
.vx-msg-act-copy:hover{background:#f2f8ff;color:#1890ff}
</style>
<script id="vx-chat-copy-js">
/* ===================== 消息「复制」按钮：复制接口返回的原始 content =====================
 * 按钮由 vx-chat-features-js 的 ensureActions 挂到 .vx-msg-actions 中（引用右侧）；
 * 复制优先 navigator.clipboard.writeText，失败降级 textarea + document.execCommand('copy')；
 * 成功/失败均用小 toast 轻提示（非阻塞）；图片消息不显示复制按钮。
 */
(function(){
  'use strict';

  var toastEl = null;
  var toastTimer = null;

  function ensureToast(){
    if(toastEl && toastEl.parentNode) return toastEl;
    toastEl = document.getElementById('vx-copy-toast');
    if(!toastEl){
      toastEl = document.createElement('div');
      toastEl.id = 'vx-copy-toast';
      document.body.appendChild(toastEl);
    }
    return toastEl;
  }
  function toast(msg){
    try{
      var el = ensureToast();
      if(!el) return;
      el.textContent = String(msg || '');
      el.classList.add('vx-copy-toast-show');
      if(toastTimer){ clearTimeout(toastTimer); toastTimer = null; }
      toastTimer = setTimeout(function(){
        el.classList.remove('vx-copy-toast-show');
        toastTimer = null;
      }, 1800);
    }catch(e){}
  }

  function fallbackCopy(text, done){
    var ta = null;
    try{
      ta = document.createElement('textarea');
      ta.value = text;
      ta.setAttribute('readonly', 'readonly');
      ta.style.position = 'fixed';
      ta.style.top = '0';
      ta.style.left = '-9999px';
      ta.style.opacity = '0';
      document.body.appendChild(ta);
      var ok = false;
      try{
        ta.focus();
        ta.select();
        try{ ta.setSelectionRange(0, ta.value.length); }catch(e1){}
        ok = document.execCommand('copy');
      }catch(e2){ ok = false; }
      done(!!ok);
    }catch(e3){
      done(false);
    }finally{
      try{ if(ta && ta.parentNode) ta.parentNode.removeChild(ta); }catch(e4){}
    }
  }

  function copyText(text, done){
    var finished = false;
    function finish(ok){
      if(finished) return;
      finished = true;
      try{ done(!!ok); }catch(e){}
    }
    try{
      if(navigator.clipboard && typeof navigator.clipboard.writeText === 'function'){
        navigator.clipboard.writeText(text).then(function(){ finish(true); }, function(){ fallbackCopy(text, finish); });
        return;
      }
    }catch(e){}
    fallbackCopy(text, finish);
  }

  function bind(){
    if(!window.jQuery) return;
    var $ = window.jQuery;
    $(document).on('click', '.vx-msg-act-copy', function(e){
      e.preventDefault();
      e.stopPropagation();
      var $btn = $(this);
      var $li = $btn.closest('li');
      var raw = $li.attr('data-vx-raw');
      var type = $li.attr('data-vx-type') || 'text';
      if(type === 'img'){ toast('图片消息不支持复制文本'); return; }
      if(raw === undefined || raw === null || raw === ''){ toast('该消息没有可复制的文本'); return; }
      copyText(String(raw), function(ok){
        toast(ok ? '已复制' : '复制失败，请手动选择复制');
      });
    });
    window.vxCopyMessageText = copyText;
  }

  if(document.readyState === 'loading'){
    document.addEventListener('DOMContentLoaded', bind);
  }else{
    bind();
  }
})();
</script>
</body>
</html>