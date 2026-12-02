<%@page language="java" pageEncoding="utf-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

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
							<span class="vx-qr-composer-label">新增快捷回复（保存后自动显示在输入框上方）</span>
							<div class="vx-qr-composer-row">
								<input type="text" id="vx-quick-reply-composer-input" maxlength="200" placeholder="输入快捷回复内容，按 Enter 保存">
								<button type="button" class="vx-qr-btn vx-qr-btn-primary" id="vx-quick-reply-composer-save">保存</button>
								<button type="button" class="vx-qr-btn" id="vx-quick-reply-composer-cancel">取消</button>
							</div>
						</div>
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
							send_time_stmp: send_time_stmp
						},
						url: "<%=basePath%>public/newAdminOnlineChatAction!send.action",
						success: function(data) {
							var res = $.parseJSON(data);
							var msgId = "#" + res.data.send_time_stmp;
							if (res.code == 0) {
								$(msgId).remove();
								getMsgDetailList($("#partyid").val(),false);
								getMsgDetailList($("#partyid").val(),true);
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
        <p id="vx-quick-reply-subtitle">共 5 条 · 修改后自动保存，并显示在输入框上方</p>
      </div>
      <button type="button" class="vx-qr-close" id="vx-quick-reply-close" title="关闭" aria-label="关闭">×</button>
    </div>
    <div class="vx-qr-add">
      <input type="text" id="vx-quick-reply-new" maxlength="200" placeholder="输入新的快捷回复，按 Enter 保存">
      <button type="button" class="vx-qr-btn vx-qr-btn-primary" id="vx-quick-reply-add">添加</button>
    </div>
    <div class="vx-qr-listwrap">
      <div id="vx-quick-reply-items"></div>
    </div>
    <div class="vx-qr-foot">
      <p class="vx-qr-tip">提示：点击快捷回复自动填入英文翻译，按住 Shift 点击可填入原文；所有修改即时自动保存。</p>
      <div class="vx-qr-foot-actions">
        <button type="button" class="vx-qr-btn" id="vx-quick-reply-reset">恢复默认</button>
        <button type="button" class="vx-qr-btn vx-qr-btn-primary" id="vx-quick-reply-done">完成</button>
      </div>
    </div>
  </div>
</div>
<div id="vx-quick-reply-toast"></div>

<script>
/* ===================== 快捷回复 Quick Reply =====================
 * 数据保存在 localStorage（vexus_admin_quick_replies）。
 * 添加 / 编辑 / 删除即时自动保存，并同步渲染到客服输入框上方的快捷语栏。
 * 弹窗只能通过「完成 / × / Esc」关闭：点击遮罩不会关闭，输入草稿自动保留。
 */
(function(){
  'use strict';

  var KEY='vexus_admin_quick_replies';
  var DRAFT_KEY='vexus_admin_quick_replies_draft_v2';
  var EN_CACHE_KEY='vexus_quick_reply_en_cache';
  var TRANSLATE_URL='/realtime/translate';
  var TRANSLATE_TARGET='en';
  var MAX_LEN=200;
  var CJK=/[\u4E00-\u9FFF\u3000-\u303F\uFF00-\uFFEF]/;

  var DEFAULTS=[
    '您好，请问有什么可以帮您？',
    '请稍等，我正在为您查询。',
    '请提供您的 UID 或订单号，方便帮您核实。',
    '提现前请确认提现网络和收款地址一致。',
    '感谢您的耐心等待。'
  ];

  var enCache={};
  try{ var cachedEn=localStorage.getItem(EN_CACHE_KEY); if(cachedEn) enCache=JSON.parse(cachedEn)||{}; }catch(e){ enCache={}; }
  function saveEnCache(){ try{ localStorage.setItem(EN_CACHE_KEY, JSON.stringify(enCache)); }catch(e){} }

  var state={
    list: [],
    editingIndex: -1,
    editText: '',
    draft: { newReply:'', composer:'', edit:null },
    resetArmed: false,
    toastTimer: null,
    resetTimer: null
  };

  function el(id){ return document.getElementById(id); }
  function storeGet(k){ try{ return localStorage.getItem(k); }catch(e){ return null; } }
  function storeSet(k,v){ try{ localStorage.setItem(k,v); }catch(e){} }
  function normalizeText(t){
    return String(t==null ? '' : t).replace(/\r\n?/g,'\n').replace(/\s+$/,'').replace(/^\s+/,'').slice(0, MAX_LEN);
  }

  /* ---------------- 数据读写 ---------------- */
  function loadList(){
    var raw=storeGet(KEY);
    if(raw===null) return DEFAULTS.slice();
    try{
      var arr=JSON.parse(raw);
      if(!Array.isArray(arr)) return DEFAULTS.slice();
      /* 已有数据原样保留（不裁剪/不改写），只过滤空项，避免旧数据 >200 字被静默截断 */
      return arr.map(function(x){
        if(typeof x==='string') return x;
        if(x && typeof x.text==='string') return x.text;
        return '';
      }).filter(function(s){ return s && s.replace(/\s/g,'').length; });
    }catch(e){ return DEFAULTS.slice(); }
  }
  function persistList(){ storeSet(KEY, JSON.stringify(state.list)); }

  function loadDraft(){
    var out={ newReply:'', composer:'', edit:null };
    var raw=storeGet(DRAFT_KEY);
    if(!raw) return out;
    try{
      var d=JSON.parse(raw);
      if(d && typeof d==='object'){
        out.newReply = typeof d.newReply==='string' ? d.newReply : '';
        out.composer = typeof d.composer==='string' ? d.composer : '';
        if(d.edit && typeof d.edit.index==='number' && typeof d.edit.text==='string') out.edit={index:d.edit.index, text:d.edit.text};
      }
    }catch(e){}
    return out;
  }
  function persistDraft(){
    if(state.editingIndex>=0) state.draft.edit={index:state.editingIndex, text:state.editText};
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

  /* ---------------- 翻译 & 填入输入框 ---------------- */
  function setSendText(text){
    var ta=el('send-textarea');
    if(!ta) return;
    ta.value=text || '';
    ta.focus();
    try{ ta.dispatchEvent(new Event('input',{bubbles:true})); }catch(e){}
  }
  function translateToEnglish(text, cb){
    if(!CJK.test(text)){ cb(text); return; }
    if(enCache[text]){ cb(enCache[text]); return; }
    var done=false, timer=null, controller=null;
    function finish(value){
      if(done) return;
      done=true;
      if(timer){ clearTimeout(timer); timer=null; }
      try{ if(controller) controller.abort(); }catch(e){}
      cb(value);
    }
    try{
      timer=setTimeout(function(){ finish(null); }, 5000); /* 翻译服务超时保护，避免 chip 永久卡在“翻译中” */
      controller=(typeof AbortController!=='undefined') ? new AbortController() : null;
      var opts={
        method:'POST',
        headers:{'Content-Type':'application/json'},
        body:JSON.stringify({target:TRANSLATE_TARGET, texts:[text]})
      };
      if(controller) opts.signal=controller.signal;
      fetch(TRANSLATE_URL,opts).then(function(r){ return r.json(); }).then(function(res){
        var tr=(res && res.translations) ? res.translations[text] : '';
        if(tr && tr!==text){ enCache[text]=tr; saveEnCache(); finish(tr); }
        else { finish(null); }
      }).catch(function(){ finish(null); });
    }catch(e){ finish(null); }
  }

  /* ---------------- 渲染：输入框上方快捷语栏 ---------------- */
  function renderBar(flashText){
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
    state.list.forEach(function(text, i){
      var b=document.createElement('button');
      b.type='button';
      b.className='vx-qr-chip';
      if(flashText && text===flashText) b.className+=' vx-qr-flash';
      b.setAttribute('data-index', String(i));
      b.textContent=text;
      b.title=text+'\n点击填入英文翻译，Shift+点击填入原文';
      box.appendChild(b);
    });
    if(flashText){
      var chips=box.querySelectorAll('.vx-qr-chip');
      for(var i=0;i<chips.length;i++){
        if(chips[i].textContent===flashText){ scrollChipIntoView(chips[i]); break; }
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
    if(sub) sub.textContent='共 '+state.list.length+' 条 · 修改后自动保存，并显示在输入框上方';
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

    state.list.forEach(function(text, i){
      var row=document.createElement('div');
      row.className='vx-qr-item'+(state.editingIndex===i ? ' vx-editing' : '');
      row.setAttribute('data-index', String(i));

      var num=document.createElement('span');
      num.className='vx-qr-num';
      num.textContent=String(i+1);
      row.appendChild(num);

      if(state.editingIndex===i){
        var editRow=document.createElement('div');
        editRow.className='vx-qr-editrow';
        var input=document.createElement('input');
        input.type='text';
        input.maxLength=MAX_LEN;
        input.setAttribute('data-role','edit-input');
        input.value=state.editText;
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
        editRow.appendChild(input);
        editRow.appendChild(save);
        editRow.appendChild(cancel);
        row.appendChild(editRow);
      }else{
        var txt=document.createElement('span');
        txt.className='vx-qr-text';
        txt.textContent=text;
        row.appendChild(txt);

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
      var editInput=box.querySelector('[data-role="edit-input"]');
      if(editInput){
        try{ editInput.focus(); editInput.setSelectionRange(editInput.value.length, editInput.value.length); }catch(e){ editInput.focus(); }
      }
    }
  }

  /* ---------------- 添加 / 编辑 / 删除 ---------------- */
  function flashChipByText(text){
    var box=el('vx-quick-reply-list');
    if(!box) return;
    var chips=box.querySelectorAll('.vx-qr-chip');
    for(var i=0;i<chips.length;i++){
      if(chips[i].textContent===text){
        chips[i].classList.remove('vx-qr-flash');
        void chips[i].offsetWidth;
        chips[i].classList.add('vx-qr-flash');
        scrollChipIntoView(chips[i]);
        return;
      }
    }
  }
  function addReply(rawText){
    var text=normalizeText(rawText);
    if(!text){ notify('请先输入快捷回复内容'); return false; }
    var dup=state.list.indexOf(text);
    if(dup>=0){
      renderBar();
      flashChipByText(text);
      notify('该快捷语已存在');
      return false;
    }
    state.list.push(text);
    persistList();
    renderBar(text);
    if(state.editingIndex>=0){ state.editingIndex=-1; state.editText=''; state.draft.edit=null; }
    renderModal();
    notify('已添加快捷语');
    return true;
  }
  function removeReply(index){
    if(index<0 || index>=state.list.length) return;
    var text=state.list[index];
    state.list.splice(index,1);
    if(state.editingIndex===index){ state.editingIndex=-1; state.editText=''; state.draft.edit=null; }
    else if(state.editingIndex>index){ state.editingIndex--; }
    persistList();
    renderBar();
    renderModal();
    notify('已删除 1 条快捷语', '撤销', function(){
      var at=Math.min(index, state.list.length);
      state.list.splice(at,0,text);
      /* 撤销后重新对齐编辑态/编辑草稿的下标，避免保存到相邻条目 */
      if(state.editingIndex>=at) state.editingIndex++;
      if(state.draft.edit && state.draft.edit.index>=at) state.draft.edit.index++;
      persistList();
      persistDraft();
      renderBar(text);
      renderModal();
      notify('已撤销删除');
    });
  }
  function startEdit(index){
    if(index<0 || index>=state.list.length) return;
    state.editingIndex=index;
    state.editText = (state.draft.edit && state.draft.edit.index===index) ? state.draft.edit.text : state.list[index];
    persistDraft();
    renderModal();
  }
  function cancelEdit(){
    state.editingIndex=-1;
    state.editText='';
    state.draft.edit=null;
    persistDraft();
    renderModal();
  }
  function saveEdit(){
    if(state.editingIndex<0) return;
    var index=state.editingIndex;
    var text=normalizeText(state.editText);
    if(!text){ notify('快捷语内容不能为空'); return; }
    if(state.list.some(function(x,i){ return i!==index && x===text; })){
      notify('该快捷语已存在');
      return;
    }
    state.list[index]=text;
    state.editingIndex=-1;
    state.editText='';
    state.draft.edit=null;
    persistList();
    persistDraft();
    renderBar(text);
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
    var inp=el('vx-quick-reply-composer-input');
    if(!c || !inp) return;
    c.classList.add('vx-open');
    inp.value=state.draft.composer || '';
    setTimeout(function(){
      try{ inp.focus(); inp.setSelectionRange(inp.value.length, inp.value.length); }catch(e){ inp.focus(); }
    }, 30);
  }
  function closeComposer(){
    var c=el('vx-quick-reply-composer');
    var inp=el('vx-quick-reply-composer-input');
    if(inp) state.draft.composer=inp.value;
    persistDraft();
    if(c) c.classList.remove('vx-open');
  }
  function saveComposer(){
    var inp=el('vx-quick-reply-composer-input');
    if(!inp) return;
    if(addReply(inp.value)){
      inp.value='';
      state.draft.composer='';
      persistDraft();
      try{ inp.focus(); }catch(e){}
    }
  }
  function openModal(){
    var m=el('vx-quick-reply-modal');
    if(!m) return;
    ensureMounted();
    if(state.draft.edit && state.draft.edit.index>=0 && state.draft.edit.index<state.list.length){
      state.editingIndex=state.draft.edit.index;
      state.editText=state.draft.edit.text;
    }else{
      state.editingIndex=-1;
      state.editText='';
      state.draft.edit=null;
    }
    var newInput=el('vx-quick-reply-new');
    if(newInput) newInput.value=state.draft.newReply || '';
    m.classList.add('vx-open');
    renderModal();
    setTimeout(function(){
      if(state.editingIndex>=0){
        var editInput=document.querySelector('#vx-quick-reply-items [data-role="edit-input"]');
        if(editInput) return;
      }
      var ni=el('vx-quick-reply-new');
      if(ni) ni.focus();
    }, 40);
  }
  function closeModal(){
    var m=el('vx-quick-reply-modal');
    if(!m) return;
    /* 关闭弹窗时解除「恢复默认」的二次确认态，避免下次打开被一次点击误清空 */
    if(state.resetArmed){
      state.resetArmed=false;
      if(state.resetTimer){ clearTimeout(state.resetTimer); state.resetTimer=null; }
      var rb=el('vx-quick-reply-reset');
      if(rb){ rb.classList.remove('vx-armed'); rb.textContent='恢复默认'; }
    }
    if(state.editingIndex>=0){
      state.draft.edit={index:state.editingIndex, text:state.editText};
    }else{
      state.draft.edit=null;
    }
    var newInput=el('vx-quick-reply-new');
    state.draft.newReply=newInput ? newInput.value : '';
    state.editingIndex=-1;
    state.editText='';
    persistDraft();
    m.classList.remove('vx-open');
  }

  /* ---------------- 恢复默认（二次确认） ---------------- */
  function resetDefaults(){
    state.list=DEFAULTS.slice();
    state.editingIndex=-1;
    state.editText='';
    state.draft.edit=null;
    persistList();
    persistDraft(); /* 同步清掉已持久化的编辑草稿，避免刷新后把旧草稿套到默认条目上 */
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
   * 原页面 .conv 固定 calc(100% - 223px)，快捷语栏占位后会把「发送/清空」挤出可视区并
   * 被 .container-mailbox 的 overflow:hidden 裁掉。这里按实际占位重算会话区高度。 */
  var fitTimer=null;
  function fitChatColumn(){
    var chat=document.querySelector('#chat_panel .chat');
    if(!chat) return;
    if(chat.clientHeight<200) return; /* 面板未展开 */
    var conv=chat.querySelector('.conv');
    var title=chat.querySelector('.title');
    var write=chat.querySelector('.write');
    var bar=el('vx-quick-reply-bar');
    if(!conv||!title||!write) return;
    var used=title.offsetHeight+(bar?bar.offsetHeight:0);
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
    var text=state.list[index];
    if(e.shiftKey){ setSendText(text); return; }
    if(chip.getAttribute('data-vx-busy')==='1') return;
    var original=chip.textContent;
    chip.setAttribute('data-vx-busy','1');
    chip.classList.add('vx-qr-busy');
    chip.textContent='翻译中…';
    translateToEnglish(text, function(out){
      /* 若翻译返回前快捷语栏已重渲染（新增/删除），原 chip 已脱离文档：不要抢输入焦点 */
      if(!chip.isConnected) return;
      chip.removeAttribute('data-vx-busy');
      chip.classList.remove('vx-qr-busy');
      chip.textContent=original;
      setSendText(out || text);
      if(!out) notify('自动翻译失败，已填入原文');
    });
  }

  function bind(){
    var bar=el('vx-quick-reply-bar');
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
    var composerInput=el('vx-quick-reply-composer-input');
    if(composerInput){
      composerInput.addEventListener('input', function(){
        state.draft.composer=this.value;
        persistDraft();
      });
      composerInput.addEventListener('keydown', function(e){
        if(e.keyCode===13){ e.preventDefault(); saveComposer(); }
        else if(e.keyCode===27){ e.preventDefault(); e.stopPropagation(); closeComposer(); }
      });
    }

    if(modal){
      modal.addEventListener('click', function(e){
        /* 点击遮罩不关闭弹窗，避免误触丢失输入 */
        if(e.target===modal){ e.stopPropagation(); }
      });
      var closeBtn=el('vx-quick-reply-close');
      if(closeBtn) closeBtn.addEventListener('click', closeModal);
      var doneBtn=el('vx-quick-reply-done');
      if(doneBtn) doneBtn.addEventListener('click', closeModal);
      var resetBtn=el('vx-quick-reply-reset');
      if(resetBtn) resetBtn.addEventListener('click', onResetClick);

      var newInput=el('vx-quick-reply-new');
      var addBtn=el('vx-quick-reply-add');
      if(addBtn) addBtn.addEventListener('click', function(){
        if(addReply(newInput ? newInput.value : '')){
          if(newInput){ newInput.value=''; newInput.focus(); }
          state.draft.newReply='';
          persistDraft();
        }
      });
      if(newInput){
        newInput.addEventListener('input', function(){
          state.draft.newReply=this.value;
          persistDraft();
        });
        newInput.addEventListener('keydown', function(e){
          if(e.keyCode===13){
            e.preventDefault();
            if(addReply(this.value)){
              this.value='';
              state.draft.newReply='';
              persistDraft();
            }
          }else if(e.keyCode===27){
            e.preventDefault();
            closeModal();
          }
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
        if(e.target && e.target.getAttribute && e.target.getAttribute('data-role')==='edit-input'){
          state.editText=e.target.value;
          persistDraft();
        }
      });
      items.addEventListener('keydown', function(e){
        if(e.target && e.target.getAttribute && e.target.getAttribute('data-role')==='edit-input'){
          if(e.keyCode===13){ e.preventDefault(); saveEdit(); }
          else if(e.keyCode===27){ e.preventDefault(); e.stopPropagation(); cancelEdit(); }
        }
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
    /* 快捷语栏占位后重算会话区高度，保证发送/清空按钮不被裁切 */
    var panel=el('chat_panel');
    if(panel && window.MutationObserver){
      try{
        new MutationObserver(scheduleFit).observe(panel,{attributes:true,attributeFilter:['style','class']});
      }catch(e){}
    }
    window.addEventListener('resize', scheduleFit);
    scheduleFit();
    /* 若上次有未完成的编辑草稿，保留在草稿中，打开弹窗时恢复 */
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
</body>
</html>