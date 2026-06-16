if (!window.location.origin) {
  window.location.origin = window.location.protocol + "//" + window.location.hostname + (window.location.port ? ':' + window.location.port: '');
}
var MUpload = (function () { 
	
	var mod = {
		cancelAddAttachAction: function(){
			window.location.href = window.location.origin + nextUrl;
		},
		renderPlupload: function(){
			pluploader = $("#uploader").plupload({
				runtimes : 'html5,flash,silverlight,html4',
				url : urlPrefix,
				filters : {
					max_file_size : '2gb'
				},
				rename: true,
				sortable: true,
				dragdrop: true,
				views: {
					list: true,
					thumbs: true, // Show thumbs
					active: 'list'
				},
				flash_swf_url : pluploadImg + 'js/Moxie.swf',
				silverlight_xap_url : pluploadImg + 'js/Moxie.xap',
				file_data_name: "versionFile",
				multipart_params : {
					"func" : "pmeattachments.uploadAttachments",
					"parentId": 0, 
					"containerId":ContainerID
				},
				init : {
					BeforeUpload: function(up, file ) {
						up.settings.multipart_params.isEnableMSUIM = file.isEnableMSUIM;
					},
					FileUploaded: function(up, file, info ) {
					 	// Called when file has finished uploading
						try{
							if( up.total.queued == 0 ){
								// go to next url
								//window.location.href = window.location.origin + nextUrl;
								//setTimeout(function() { window.location.href = window.location.origin + nextUrl }, 1500);
							}
						} catch( e ) {
							if( console ) {
								console.log( e )
							}
						}
					},
					FilesAdded: function( uploader, files ) {
						files.forEach( function( fileContainer, i, files ) {
							
						}); 
					}
				},
				preinit : {
					FileUploaded: function(up, file, info) {
						var obj = {};
						try{
							obj =  eval( "(" + info.response + ")" );
						}catch(ex){
							obj.errMsg = 'err parse JSON';
						}
						if(obj.errMsg && obj.errMsg != ''){
							var e = $('#' + file.id)
							if( e ){
								e.addClass('plupload_failed').attr('title', obj.errMsg)
									.find('.plupload_file_name').attr('title', obj.errMsg);
								file.status = plupload.FAILED;
								var html = e.find('.plupload_file_name').html();
								html+=' - <span>' + obj.errMsg+'</span>';
								e.find('.plupload_file_name').html(html);
								up.refresh();
							}
						}else{
							try{
								//parent.CARD.app.getController('Attachments').refreshAttachments()
							}catch(ex){
								
							}
						}
					}
				}
			});
			$('#form').submit(function(e) {
				if ($('#uploader').plupload('getFiles').length > 0) {
					$('#uploader').on('complete', function() {
						$('#form')[0].submit();
					});
					$('#uploader').plupload('start');
				} else {
					alert("You must have at least one file in the queue.");
				}
				return false;
			})
		},
		resize: function(){
			var winh = $('body').height() - 300;
			if( winh < 300 ){
				winh = 300;
			}
			$('#uploader_container').height(winh);
		}
	}
	return mod;
}());
//
$(function() {
	MUpload.renderPlupload();
	MUpload.resize();
	$(window).on('resize',MUpload.resize);
});