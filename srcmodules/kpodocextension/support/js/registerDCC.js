let Catcodes
var 	urlPrefix = this.baseURL
$(document).ready(function() {
	
	//getGridData();
	$('#RegisterStart').kendoButton({
		click: RegisterStart
	});
	//get Categoru Code dictionary
	$.ajax( {
			type: "GET",
			url: urlPrefix,
			data: {
				"func"	:	"kpodocex.getCategoryCodeDict"
			}
		} ).then( function( data ) {
						if( data.ok  ) {
							Catcodes = data.values
						} else {
							alert('getCategoryCodeDict data.ok = false');
			}})
 });
 let dataSource
 let RowInit
 function closeDetail() {
	 $('.k-state-selected').removeClass('k-state-selected')
	 $('#Data').addClass('hide-contact-panel');
	 $('#detailData').addClass('invisible');
}
	
function getGridData(){
	$.ajax({
		url: baseURL + '?func=kpodocex.getDocsActualRev',
		dataType: 'json',
		data: {
			"supplier_number" 		: $("#supplier_number").val(),
			"transmittal_number" 	: $("#transmittal_number").val(),
			"rtv_number" 			: $("#rtv_number").val(),
			"vdr_number" 			: $("#vdr_number").val(),
			"complete_Number" 		: $("#complete_Number").val(),
			"revision"				: $("#revision").val()
		},
		success: function(result) {
			 dataSource = new kendo.data.DataSource({
   				data: result.data,
				schema: {
					model: {
						fields: {
							complete_Number: { type: "string" },
							sequence: { type: "string" },
							revision: { type: "string" },
							category_code: { type: "string" },
							comments: { type: "string" },
							title: { type: "string" },
							supplier_number: { type: "string" },
							transmittal_number: { type: "string" },
							supplier_revision: { type: "string" },
							vdr_date: { type: "date", nullable: true },
							vdr_number: { type: "string" },
							rtv_number: { type: "string" },
							rtv_date: { type: "date", nullable: true},
							returned_code: { type: "string" },
							kpo_days: { type: "string" },
							idiOT: { type: "string" },
							id: { type: "string" }
						}
					}
				}
			});
		}
	});
}	
function RegisterStart() {
	kendo.ui.progress($("#tabstrip"), true);
	getGridData();
	setTimeout(function(){
		$('#Data').kendoGrid({
			dataSource: dataSource,
			selectable: "multiple cell",
			change: onChange,
			save: SaveRowData,
			detailInit: detailInit,
			dataBound: function(e) {
				var rows = e.sender.tbody.children();
				for (var j = 0; j < rows.length; j++) {
					var row = $(rows[j]);
					var dataItem = e.sender.dataItem(row);
				}
			},
			toolbar:  ["create"],
			columns: [
				{field: "complete_Number", 	title: "Complete Number", width:	"220px"},
				{field: "sequence", 		title: "Sequence", editor: disabledField , width: "70px"}, 
				{field: "revision", 		title: "Revision", width: "70px"}, 
				{field: "category_code", 	title: "Category code", width: "70px", editor: CatCodeAutoComplete}, 
				{field: "comments",	 		title: "Comments", width: "250px"}, 
				{field: "title", 			title: "Title", width: "400px"}, 
				{field: "supplier_number", 	title: "Supplier Number", width: "220px"}, 
				{field: "transmittal_number",title: "Transmittal Number", width: "220px"}, 
				{field: "supplier_revision",title: "Supplier Revision",width: "70px"}, 
				{field: "vdr_date", 		title: "VDR Date", width: "100px", format: "{0:dd/MM/yyyy}", type: "date",  nullable: true }, 
				{field: "vdr_number",	 	title: "VDR Number", width: "70px"}, 
				{field: "rtv_number", 		title: "RTV Number", width: "70px"}, 
				{field: "rtv_date", 		title: "Rtv date", width: "100px",format: "{0:dd/MM/yyyy}",type: "date",  nullable: true },
				{field: "returned_code", 	title: "Returned Code", width:	"70px"}, 
				{field: "kpo_days", 		title: "KPO Days", width: "70px"}, 
				{field: "idiOT",			title: "idiOT",hidden: true},
				{field: "id",			title: "id",hidden: true}
				],
			editable: true,
			sortable: true
		}); 
		kendo.ui.progress($("#tabstrip"), false);
	}, 2000)
function disabledField (container, options) {
        $('<input required data-bind="value:' + options.field + '" disabled style="width:530px"/>')
            .appendTo(container)
   }
	function CatCodeAutoComplete(container, options) {
$('<input required data-bind="value:' + options.field + '"/>')
	.appendTo(container)
	.kendoAutoComplete({
	dataSource: Catcodes,
	dataTextField: "Attr_Code",
	filter: "contains",
	minLength: 1,
	select: function (ev) {
			var dataItem = this.dataItem(ev.item.index());
			recordIDCat_code = dataItem.Attr_RecordID;
			
		},
		
});
	    }
	 function onChange(arg) {
			let uid
			let rowdata
			let cellIndex
			let idiOT
            let selected = $.map(this.select(), function(item) {
				let cellIndex = item.cellIndex
				let detailRow = $(item).closest(".k-detail-row").length
				if (detailRow > 0 && cellIndex == 0) {
					 $('#Data').removeClass('hide-contact-panel');
					 $('#detailData').removeClass('invisible');
				} else if (detailRow == 0 && cellIndex == 1){
					$('#Data').removeClass('hide-contact-panel');
					$('#detailData').removeClass('invisible');
					
				}
				uid = item.parentElement.dataset.uid
				let dataEl = arg.sender._data
				for (i=0; i< dataEl.length; i++){
					if (dataEl[i].uid == uid){
						idiOT = dataEl[i].idiOT
					}
				}
				
				$("#detailData").find("iframe").parent().remove()
				let layout
				var currentUrl = $(location).attr('origin');
				if (idiOT){
					 layout = new kendo.Layout("<iFrame style='width: 100%; height: 750px' src='"+ currentUrl +"/otcs/cs.exe?func=ll&objId="+idiOT+"' ></iFrame><button style='left:70%' id='cl' >Close Detail</button>")
					 layout.render($("#detailData"));
					$('#cl').kendoButton({
						click: closeDetail
					});
				}else {
					 $('.k-state-selected').removeClass('k-state-selected')
					 $('#Data').addClass('hide-contact-panel');
					 $('#detailData').addClass('invisible');
					 //layout = new kendo.Layout("<iFrame style='width: 100%; height: 750px' ></iFrame><button style='left:70%' id='cl' >Close Detail</button>")
				}
			});
			}
		
	function detailInit(e) {
		console.log('start init')
		RowInit = e
		$.ajax({
		url: baseURL + '?func=kpodocex.getAllRevisions',
		dataType: 'json',
		data: {
			idiOT: e.data.idiOT,
			name : e.data.supplier_number,
			rev	 : e.data.revision
		},
		success: function(result) {
            $("<div/>").appendTo(e.detailCell).kendoGrid({
                dataSource: {
                  data: result.data
                },
                change: onChange,
                save: SaveRowData,
                selectable: "multiple cell",
                scrollable: false,
                sortable: true,
                pageable: false,
                columns: [
					{field: "complete_Number", 	title: "Complete Number", width:	"215px"},
					{field: "sequence", 		title: "Sequence", editable: false, width: "70px"}, 
					{field: "revision", 		title: "Revision", width: "70px"}, 
					{field: "category_code", 	title: "Category code", width: "70px"}, 
					{field: "comments",	 		title: "Comments", width: "250px"}, 
					{field: "title", 			title: "Title", width: "400px"}, 
					{field: "supplier_number", 	title: "Supplier Number", width: "220px"}, 
					{field: "transmittal_number",title: "Transmittal Number", width: "220px"}, 
					{field: "supplier_revision",title: "Supplier Revision",width: "70px"}, 
					{field: "vdr_date", 		title: "VDR Date", width: "100px", format: "{0:dd/MM/yyyy}", type: "date"}, 
					{field: "vdr_number",	 	title: "VDR Number", width: "70px"}, 
					{field: "rtv_number", 		title: "RTV Number", width: "70px"}, 
					{field: "rtv_date", 		title: "Rtv date", width: "100px",format: "{0:dd/MM/yyyy}",type: "date"}, 
					{field: "returned_code", 	title: "Returned Code", width:	"70px"}, 
					{field: "kpo_days", 		title: "KPO Days", width: "70px"}, 
					{field: "idiOT",			title: "idiOT",hidden: true},
					{field: "id",			title: "id",hidden: true}
					],
					editable: true,
					//filterable: true,
					sortable: true
            });
        }
		});
	}
	
	 function SaveRowData (arg ){
		let keyVal = Object.keys(arg.values)
		let count = 0
		//find changed value in model and update model
		for (var key in arg.model){
			if (key == keyVal[0]){
				count = 1
				arg.model[key] = arg.values[key]
				break
			}
		}
		//if not find changeValue in model - to add value in model
		if (count == 0){
			arg.model[keyVal[0]] = arg.values[keyVal[0]]
		}
		//format dates in model before sending to server
		for (var key in arg.model){
			if ((key == "vdr_date") || (key == "rtv_date")){
				if ((arg.model[key])&& (typeof arg.model[key] != "string")){
					var strDate = arg.model[key].getFullYear() + "/" + (arg.model[key].getMonth()+1) + "/" + arg.model[key].getDate();
					arg.model[key] = strDate
				}
			}
			//clean red triangle
			if (key == "dirtyFields"){
				arg.model[key] = {}
			}
		}
		
		//cheking and added sequence number to model
		if (!(arg.model.sequence)&&(arg.model.category_code)&&(arg.model.supplier_number )){
			$.ajax({
				url: baseURL + '?func=kpodocex.getSeq',
				dataType: 'json',
				data: {
					"category_code" : arg.model.category_code,
					"supplier_number" : arg.model.supplier_number,
					"uid"	:arg.model.uid
					},
				success: function(result) {
					if (result.ok == false){
						alert("Error generating Sequencee: " + result.errMsg);
					}else {
						//getGridData();
						let data = $('#Data').data("kendoGrid")
						for (let row = 0; row< data.dataSource._data.length; row++){
							if (data.dataSource._data[row].uid == result.uid){
								data.dataSource._data[row].sequence = result.seq
							}
						}
						data.refresh()
						//detailInit(RowInit)
						//$(".k-dirty").removeClass("k-dirty")
						//$(".k-dirty-cell").removeClass(" k-dirty-cell")
					}
				}
			});
		}
		if ((arg.model.sequence)&&(arg.model.revision)&&(arg.model.category_code)){
			$.ajax({
				url: baseURL + '?func=kpodocex.SaveUpdateRow',
				dataType: 'json',
				data: {
					"complete_Number" : arg.model.complete_Number,
					"sequence" : arg.model.sequence,
					"revision" : arg.model.revision,
					"category_code" : arg.model.category_code,
					"comments" : arg.model.comments,
					"title" : arg.model.title,
					"supplier_number" : arg.model.supplier_number,
					"transmittal_number" : arg.model.transmittal_number,
					"supplier_revision" : arg.model.supplier_revision,
					"vdr_date" : arg.model.vdr_date,
					"vdr_number" : arg.model.vdr_number,
					"rtv_number" : arg.model.rtv_number,
					"rtv_date" : arg.model.rtv_date,
					"returned_code" : arg.model.returned_code,
					"kpo_days" : arg.model.kpo_days,
					"idiOT" : arg.model.idiOT,
					"id"	 : arg.model.id,
					"uid"	:arg.model.uid
					
				},
				success: function(result) {
					if (result.ok == false){
						alert("Error saving data: " + result.errMsg);
					}else {
						getGridData();
						//add new id in datasource
						let data = $('#Data').data("kendoGrid")
						for (let row = 0; row< data.dataSource._data.length; row++){
							if (data.dataSource._data[row].uid == result.uid){
								data.dataSource._data[row].id = result.id
							}
						}
						//data.refresh()
						//detailInit(RowInit)
						//$(".k-dirty").removeClass("k-dirty")
						//$(".k-dirty-cell").removeClass(" k-dirty-cell")
					}
				}
			});
		}
	}
}