$(document).ready(function() {
	
	$("#dateFrom").kendoDatePicker({
					    format: "dd/MM/yyyy"
					});
	$("#dateTo").kendoDatePicker({
					    format: "dd/MM/yyyy"
					});

	$('#tabstrip').kendoTabStrip({
		 animation: {
			 open: {
				 effects: 'fadeIn'
			 }
		 }
	 });
 	
 	let statuses = [
		{ idOT: 2, name  : "In Progress" },
		{ idOT: -1, name : "Completed" },
		{ idOT: 1, name  : "Suspended" },
		{ idOT: -2, name : "Stopped" },
		{ idOT: -3, name : "Archived" }
	];
	
	let wariks = [
		{ name : "Aksai" },
		{ name : "KPC" },
		{ name : "Not specified (for direct)" }
	];
	
	let types = [
		{ name : "Standard SAP" },
		{ name : "Direct" },
		{ name : "High value" }
	];

	$.ajax( {
		url: baseURL + '?func=warehousedocs.GetInitiators',
		dataType: 'json',
		success: function(result) {
			$('#employee').kendoComboBox({
				tagTemplate: $("#employee").html(),
				dataTextField: 'LastName',
				dataValueField: 'userID',
				dataSource: result.values,
				placeholder:'Select...',
				filter: 'contains',
				suggest: true,
				highlightFirst: false
			});
			
		},
		error: function(result) {
			console.log(result);
		}
	});
	
	$.ajax({
		url: baseURL + '?func=warehousedocs.getTasks',
		dataType: 'json',
		success: function(result) {
			$('#curTask').kendoMultiSelect({
				dataTextField: 'TaskName',
				dataValueField: 'TaskName',
				dataSource: result.tasks,
				inputmode: 'none',
				itemTemplate: '<span>#: data.TaskName #</span>',
                tagMode: 'single',
                fillMode:'solid',
				filter: 'contains',
				suggest: true,
				highlightFirst: false

			});
		},
		error: function(result) {
			console.log(result);
		}
	});
	
	$('#MRRRepRun').kendoButton({
		click: MRRRepRun
	});
	
	$('#wfStatus').kendoComboBox({
				dataTextField: 'name',
				dataValueField: 'idOT',
				dataSource: statuses,
				placeholder:'Select...',
				filter: 'contains',
				suggest: true,
				highlightFirst: false
	});
	
	$('#warehouse').kendoComboBox({
				dataTextField: 'name',
				dataValueField: 'name',
				dataSource: wariks,
				placeholder:'Select...',
				filter: 'contains',
				suggest: true,
				highlightFirst: false
	});
	
	$('#mrrType').kendoComboBox({
				dataTextField: 'name',
				dataValueField: 'name',
				dataSource: types,
				placeholder:'Select...',
				filter: 'contains',
				suggest: true,
				highlightFirst: false
	});
 });

	
function MRRRepRun() {
	kendo.ui.progress($("#tabstrip"), true);
	let dateFrom;
	let dateTo;
	let dateFromFormat = $('#dateFrom').data('kendoDatePicker').value();
	if (dateFromFormat == null) {
		dateFrom = '';
	}
	else {
		dateFrom = Intl.DateTimeFormat('en-Us').format(dateFromFormat);
	}
		
	let dateToFormat = $('#dateTo').data('kendoDatePicker').value();
	if (dateToFormat == null){
		dateTo = '';
	}
	else {
		dateTo = Intl.DateTimeFormat('en-Us').format(dateToFormat);
	}
	
	$('#MRRRepData').empty();
	$.ajax({
		url: baseURL + '?func=warehousedocs.getWFList',
		dataType: 'json',
		data: {
			wfName	: $('#wfName').val(),
			wfStatus: $('#wfStatus').data('kendoComboBox').value(),
			employee: $('#employee').data('kendoComboBox').value(),
			warehouse: $('#warehouse').data('kendoComboBox').value(),
			mrrType: $('#mrrType').data('kendoComboBox').value(),
			curTask: JSON.stringify($('#curTask').data('kendoMultiSelect').value()),
			dateFrom: dateFrom,
			dateTo: dateTo
		},
		success: function(result) {
			kendo.ui.progress($("#tabstrip"), false);
			if (result.ok){
				for (i = 0; i < result.data.length; i++){
					switch (result.data[i].Work_Status){
						case 2 : result.data[i].Work_Status = 'In Progress';
							break;
						case -1: result.data[i].Work_Status = 'Completed';
							break;
						case 1: result.data[i].Work_Status = 'Suspended';
							break;
						case -2: result.data[i].Work_Status = 'Stopped';
							break;
						case -3: result.data[i].Work_Status = 'Archived';
							break;
					}
				}
				$('#MRRRepData').kendoGrid({
					toolbar: ["excel"],
					excelExport: function(e) {
						e.preventDefault();
						var workbook = e.workbook;
						
						var data = e.data
						var sheet = workbook.sheets[0];
						var urlPrefix = window.location.protocol + "//" + window.location.host + window.location.pathname;
						
						for (var i = 1; i < sheet.rows.length; i++) {
							var row = sheet.rows[i];
							// we create a formula hyperlink
							row.cells[0].formula = '=HYPERLINK("' + urlPrefix +"?func=work.statusheader&PaneIndex=1&workid="+data[i-1].WorkID+"&subworkid="+data[i-1].SubWorkID+'" ,"' + row.cells[0].value + '")';
							// We set the color property as blue, underlined and right aligned to make it look like a link
							row.cells[0].format = '[Blue]';
							row.cells[0].underline = true;
							row.cells[0].textAlign = 'right';
							for (var cellIndex = 0; cellIndex < row.cells.length; cellIndex ++) {
								var cell = row.cells[cellIndex];
								if(cell.value && cell.value.toString().indexOf("<br/>") >= 0){
									cell.value = cell.value.replace("<br/>", "\n");
									cell.wrap = true;
								}
								if (data[i-1].TimeEnginReview > data[i-1].ReviewPlan) {
									cell.background = '#ffa3b1';
									
								}
							}
						}
						kendo.saveAs({
							dataURI: new kendo.ooxml.Workbook(workbook).toDataURL(),
							fileName: "REPORT MRR.xlsx"
						});
					},
					dataSource: {
						data: result.data
					},
					groupable: {
						showFooter: true
					},
					detailInit: detailInit,
					/*aggregate: [
						{ field: "ReviewPlan", aggregate: "average" },
						{ field: "ReviewOverdue", aggregate: "average" },
						{ field: "KPODocNumber", aggregate: "count" }
					],*/
					dataBound: function(e) {
						var rows = e.sender.tbody.children();
						for (var j = 0; j < rows.length; j++) {
							var row = $(rows[j]);
							var dataItem = e.sender.dataItem(row);
							//var factDays = dataItem.get("TimeEnginReview");
							//var planDays = dataItem.get("ReviewPlan");
							//if (factDays > planDays) {
							//	row.addClass("redrowcolor");
							//}
						}
					},
					columns: [{
						field: "Title",
						title: "Link to WF",
						filterable: true,
						//template: kendo.template("<a href='https://ecm2.kio.kz/otcs/cs.exe/open/#=DataID#' target='_blank'>#= KPODocNumber #</a>"),
						template: kendo.template("<a href='" + baseURL +"?func=work.statusheader&PaneIndex=1&workid=#=WorkID#&subworkid=#=SubWorkID#' target='_blank'>#= Title #</a>"),
						aggregates: ["count"],
						groupFooterTemplate: "Count: #=count#",
						//footerTemplate: "Count: #=count#",
						width:	300
					}, {
						field: "Work_Status",
						title: "Status",
						filterable: true,
						width: 70
					}, {
						field: "Initiator",
						title: "Initiator",
						filterable: true,
						width: 200
					}, {
						field: "warehouse",
						title: "Warehouse",
						filterable: true,
						width: 100
					}, {
						field: "mrrType",
						title: "MRR Type",
						filterable: true,
						width:	100
					}, {
						field: "DateInitiated",
						title: "Date Initiated",
						width: 100,
						format: "{0:dd/MM/yyyy}",
						filterable: true,
						type: "date"
					}, 	{
						field: "DateCompleted",
						title: "Date Completed",
						width: 100,
						format: "{0:dd/MM/yyyy}",
						filterable: true,
						type: "date"
					}, {
						field: "curentTask",
						title: "Current Task",
						filterable: true,
						width:	150,
						template: kendo.template("#if (Work_Status === 'OK') {#<span>#=curentTask#</span><br><a href='" + baseURL +"?func=work.TaskDetail&WorkID=#=WorkID#&SubWorkID=#=SubWorkID#&TaskID=#=CurTaskID#&nexturl=/cs.exe?func=work.workflows' target='_blank'>Reassign</a>#}else{#<span>#if (curentTask===null){''}else{##=curentTask##}#</span>#}#")
					}, {
						field: "CurPerformer",
						title: "Current Performer",
						filterable: true,
						width:	150
					}, {
						field: "DateAccept",
						title: "Date Accepted",
						width: 100,
						format: "{0:dd/MM/yyyy}",
						filterable: true,
						type: "date"
					}, {
						field: "DateReassign",
						title: "Date Reassigned",
						width: 100,
						format: "{0:dd/MM/yyyy}",
						filterable: true,
						type: "date"
					}],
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
			console.log(result);
		}
	});
	
	function detailInit(e) {
		$.ajax({
		url: baseURL + '?func=warehousedocs.getTaskDetail',
		dataType: 'json',
		data: {
			SubWorkID: e.data.SubWorkID
		},
		success: function(result) {
			/*console.log(result.data);
			for (i = 0; i < result.data.length; i++){
				switch (result.data[i].status){
					case 5 : result.data[i].status = 'Current Task';
						break;
					case 2 : result.data[i].status = 'Current Task';
						break;
					case -1: result.data[i].status = 'Completed';
						break;
					case -2: result.data[i].status = 'Processed in previous iteration';
						break;
				}
			}*/
            $("<div/>").appendTo(e.detailCell).kendoGrid({
                dataSource: {
                  data: result.data
                },
                scrollable: false,
                sortable: true,
                pageable: false,
                columns: [{
						field: "TaskName",
						title: "Task Name",
						filterable: true,
						width: 300
					}, {
						field: "status",
						title: "Status",
						filterable: true,
						width: 100,
					}, {
						field: "performer",
						title: "Performer",
						filterable: true,
						width: 150
					}, 	{
						field: "dateReady",
						title: "Date Ready",
						width: 100,
						format: "{0:dd/MM/yyyy HH:mm}",
						filterable: true,
						type: "date"
					},	{
						field: "dateDone",
						title: "Date Done",
						width: 100,
						format: "{0:dd/MM/yyyy HH:mm}",
						filterable: true,
						type: "date"
					}, {
						field: "days",
						title: "Review days",
						filterable: true,
						width: 50
					}],
            });
        }
		});
	}

}