$(document).ready(function() {
	$('#Data').empty();
	$.ajax({
		url: baseURL + '?func=kpodocex.getBooksList',
		dataType: 'json',
		data: {
			//wfName	: $('#wfName').val(),
			//wfStatus: $('#wfStatus').data('kendoComboBox').value(),
			//employee: $('#employee').data('kendoComboBox').value(),
			//warehouse: $('#warehouse').data('kendoComboBox').value(),
			//mrrType: $('#mrrType').data('kendoComboBox').value(),
			//carTask: $('#carTask').data('kendoComboBox').value(),
			//dateFrom: dateFromn,
			//dateTo: dateTo
		},
		success: function(result) {
			kendo.ui.progress($("#tabstrip"), false);
			if (result.ok){
				console.log(result);
				$('#Data').kendoGrid({
					dataSource: {
						data: result.data
					},
					//selectable: "multiple cell",
					//change: onChange,
					detailInit: detailInit,
					dataBound: function(e) {
						var rows = e.sender.tbody.children();
						for (var j = 0; j < rows.length; j++) {
							var row = $(rows[j]);
							var dataItem = e.sender.dataItem(row);
						}
					},
					columns: [{
						field: "name",
						title: "Name",
						template: kendo.template("<a href='" + baseURL + "/open/#=id#' target='_blank'>#= name #</a>"),
						width:	220
					}, {
						field: "rev",
						title: "Revision",
						//filterable: true,
						width: 50
					}, {
						field: "SuplDocNum",
						title: "Supplier Document Number",
						editable: false,
						width: 220
					}, {
						field: "id",
						title: "id",
						hidden: true
						//filterable: t,rue,
						//width:	50
					}],
					//editable: true,
					filterable: true,
					sortable: true
				});
			}
			else {
				console.log(result)
			}
		},
		error: function(result) {
			kendo.ui.progress($("#tabstrip"), false);
			console.log(result.errMsg);
		}
	});
	
	function detailInit(e) {
		console.log('start init')
		$.ajax({
		url: baseURL + '?func=kpodocex.BookDetail',
		dataType: 'json',
		data: {
			id: e.data.id,
			SDocNum : e.data.SuplDocNum,
		},
		success: function(result) {
            $("<div/>").appendTo(e.detailCell).kendoGrid({
                dataSource: {
                  data: result.data
                },
                scrollable: false,
                pageable: false,
                columns: [{
						field: "Name",
						title: "Name",
						template: kendo.template("<a href='" + baseURL + "/open/#=DataID#' target='_blank'>#= Name #</a>"),
						width:	220
					}, {
						field: "DataID",
						title: "ID",
						hidden: true,
						width: 50
					}, {
						field: "rev",
						title: "Revision",
						//filterable: true,
						width: 50
					}, {	
						field: "transmittal",
						title: "Supplier Transmittal Number",
						//filterable: true,
						width: 200
					}, {
						field: "trans_name",
						title: "VDR",
						template: cellTemplate,
						width: 50
					}],
					//editable: true,
					//filterable: true,
					sortable: true
            });
        }
		});
	}
function cellTemplate(data){
		let html
		if(data.trans_id){
			html = "<a href='" + baseURL + "/open/"+data.DataID +"' target='_blank'>"+ data.trans_name+"</a>"
		}else {
			html = ""
		}
		return html
	};
});
