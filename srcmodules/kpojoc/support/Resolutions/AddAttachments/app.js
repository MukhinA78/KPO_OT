

Dropzone.options.myAwesomeDropzone = {
	paramName: "fileSelect",
	dictDefaultMessage: gv_data.tr.UploadFilesHere,
	createImageThumbnails: false,
	timeout: 180000, //milliseconds
	maxFilesize: 2048,
	//acceptedFiles: "image/*, application/pdf, application/vnd.openxmlformats-officedocument.spreadsheetml.sheet, application/vnd.ms-excel",
	init: function() {
    	this.on('success', function( file, res ){

     		$("#uploadFile").hide();
     		var apendRow = "<tr class='browseRow1'> " +
				"<td><img height='1' alt='' src='/img/px.gif' width='2' border='0'></td> " +
				"<td valign='middle' class='browseItemType' nowrap><span>" + res.img + "</span></td> " +
				"<td><img height='1' alt='' src='/img/px.gif' width='2' border='0'></td> " +
				"<td valign='middle' class='browseItemName' scope='rowgroup'><span>" + res.name + "</span> " +				
				"</td> " +
				"<td><img height='1' alt='' src='/img/px.gif' width='2' border='0'></td> "
				if (!res.ok) {
					apendRow += "<td valign='middle' class='browseItemStatus'><span class='error'>" + res.status + "</span></td> "
	     		} else {
	     			apendRow += "<td valign='middle' class='browseItemStatus'><span id='data_status'>" + res.status + "</span></td> "
	     		}
				
     		apendRow += "</tr>"
     		apendRow += "<tr class='horizontalCellDivider'><td class='browseRowDivider' colspan='100'><img height='1' alt='' src='/img/spacer.gif' width='1' border='0'></td></tr>"
 	     	$("#actionstatus2 tbody").append( apendRow );
 	     	$("#result").show();
    	});
  	},
  	accept: function(file, done) {
  		done();
  		var loader = gv_data.loader;
  		$(".dz-size").html(gv_data.loader);
  	}
};