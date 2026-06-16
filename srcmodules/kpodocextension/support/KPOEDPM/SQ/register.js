$(document).ready(function() {
	
	$("#dateFrom").kendoDatePicker({
					format: "dd/MM/yyyy"
					});
	$("#dateTo").kendoDatePicker({
					format: "dd/MM/yyyy"
					});
					
	$.ajax({
		url: baseURL + '?func=kpodictionaries.GetCurrentDictionaryData&currentDictionaryID=28001&limit=1000&page=1',
		dataType: 'json',
		success: function(result) {
			for (i = 0; i < result.DicrionaryGridData.length; i++)
			
			$('#areacode').kendoComboBox({
				dataTextField: 'Attr_Code',
				dataValueField: 'Attr_Code',
				dataSource: result.DicrionaryGridData,
				filter: 'contains',
				suggest: true,
				template: '<span>#: Attr_Code # #: Attr_Description #</span>',
				noDataTemplate: 'No results found.'
			});
		},
		error: function(result) {
			console.log(result);
		}
	});
	
	$('#run').kendoButton({
		click: getReport
	});
	
	$("#fileAddFormSubmitBtn").click( function(e){
		e.preventDefault();
		if ( $("#fileAddForm")[0].checkValidity() ) {
			var form = $('#fileAddForm')[0];
			var formData = new FormData(form);

			$.ajax({
				url:baseURL,
				dataType: 'json',
				type: 'POST',
				async: false,
				data: formData,
				processData: false,
				contentType: false,
				success: function(result) {
					if (result.ok) {
						alert("New version is uploaded.");
					} else {
						console.log(result);
						alert("Error: " + result.errMsg);
					}
				},
				error: function(result) {
					console.log(result);
					alert("Error: " + result);
				}
			});
			document.getElementById("addFileDialog").close();
		} else {
			$("#fileAddForm")[0].reportValidity();
		}
		
	});
	
	$("#documentAddFormSubmitBtn").click( function(e){
		e.preventDefault();
		if ( $("#documentAddForm")[0].checkValidity() ) {
			var form = $('#documentAddForm')[0];
			var formData = new FormData(form);

			$.ajax({
				url:baseURL,
				dataType: 'json',
				type: 'POST',
				async: false,
				data: formData,
				processData: false,
				contentType: false,
				success: function(result) {
					if (result.ok) {
						alert("New document is uploaded.");
					} else {
						console.log(result);
						alert("Error: " + result.errMsg);
					}
				},
				error: function(result) {
					console.log(result);
					alert("Error: " + result);
				}
			});
			document.getElementById("addDocumentDialog").close();
			//refresh detail template
		} else {
			$("#documentAddForm")[0].reportValidity();
		}
		
	});
	
	
});

function getAttach(DocSQID,DocSQAID,DocSQCOID) {
	var data = [];
	$.ajax({
		url: baseURL + '?func=kpoedpm.getSQDetails',
		dataType: 'json',
		async:false,
		data: {
			DocSQID: DocSQID,
			DocSQAID: DocSQAID,
			DocSQCOID: DocSQCOID
		},
		success: function(result) {
			data = result.data;
		},
		error: function(result) {
			console.log(result);
		}
	});

	return data;
}


function addVersion(id) {

	//clear previous
	$("#file").val(null);
	$("#docAddVerID").val(id);
	
	const addFileDialog = document.getElementById("addFileDialog");
	addFileDialog.showModal();
	
	//alert("Add version");
}

function addDocument(id, isMaster) {
	
	$("#fileDoc").val(null);
	$("#compID").val(id);
	$("#isMaster").val(isMaster);
	
	const addDocumentDialog = document.getElementById("addDocumentDialog");
	addDocumentDialog.showModal();
}

function addMaster(id) {
	addDocument(id, true);
}

function addAttachment(id) {
	addDocument(id, false);
}

function delAttachment(id, pid) {

	if (confirm("Are you really want to delete this attachment?")) {
		$.ajax({
			url: baseURL + '?func=kpoedpm.delDocument',
			dataType: 'json',
			async:false,
			data: {
				compID: pid,
				docID: id
			},
			success: function(result) {
				if (result.ok) {
					alert("The document has been deleted.");
				} else {
					console.log(result);
					alert("Error: " + result.errMsg);
				}
			},
			error: function(result) {
				console.log(result);
			}
		});
	} else {
		alert("Document deletion has been cancelled.");
	}

}

function editRevision(id) {
	//edit category
	//if it is the last revision -> edit in main
	console.log(id);
	var host = document.location.host;
	//kendo.alert("E");
	$.ajax({
			url: baseURL + '?func=kpoedpm.makeReleaseChangeable',
			dataType: 'json',
			async:false,
			data: {
				revID: id
			},
			success: function(result) {
				if (result.ok) {
					//alert("The revision has been updated");
					var link = "http://"+host+"/otcs/cs.exe?func=ll&_caller=ngdmenu&objId="+id+"&objAction=attrvaluesedit&version=0";
					if ("catdef" in result) {
						link += "&AttrSet=%7B" + result.catdef[0] + "%2C" + result.catdef[1] + "%7D";
					}
					link += "&nexturl=%2Fotcs%2Fcs.exe%3Ffunc%3Dcsui.closewindow";
					window.open(link,"test", "width=850,height=800");
				} else {
					console.log(result);
					alert("Error: " + result.errMsg);
				}
			},
			error: function(result) {
				console.log(result);
			}
	});
}

function createNewRevision(id) {
	kendo.alert("CR");
}

function createNewCompound() {
	kendo.alert("CR");
}

function openDocument() {
	kendo.alert("O");
}

function downloadDocument() {
	//if main -> to zip
	kendo.alert("D");
}

function Refresh(el) {
	var par = $(el).closest(".k-detail-row");
	var mas = par[0].previousElementSibling;
	var uid = mas.dataset.uid;
	var template = kendo.template($("#detailTemplate").html());
	var data = $("#data").data("kendoGrid").dataSource.getByUid(uid);
	var row = $(el).closest(".k-detail-cell");
	var result = template(data);
	row[0].innerHTML = result;
}

/*function detailExpand(e) {
	var i = e;
	var data = e.data;
}*/

/*function detailInit(e) {
	var detailRow = e.detailRow;
	var data = e.data
	data.baseURL = baseURL;
	data.attach = getAttach(data.DocSQID,data.DocSQAID,data.DocSQCOID);
	
	var template = kendo.template($("#detailTemplate").html());
	$('#rowdetails').html(template(data));
	
}*/

function getReport() {

	$('#data').empty();
	let dateFrom;
	let dateTo;
	
	kendo.ui.progress($("#tabstrip"), true);
	
	let dateFromFormat = $('#dateFrom').data('kendoDatePicker').value();
	if (dateFromFormat == null){dateFromFormat = ''}
	else {dateFrom = Intl.DateTimeFormat('en-Us').format(dateFromFormat)}
	let dateToFormat = $('#dateTo').data('kendoDatePicker').value();
	if (dateToFormat == null){dateToFormat = ''}
	else {dateTo = Intl.DateTimeFormat('en-Us').format(dateToFormat)}
	
	$.ajax({
		url: baseURL + '?func=kpoedpm.getSQRegisterData',
		dataType: 'json',
		data: {
			AreaCode: $('#areacode').data('kendoComboBox').value(),
			DateFrom: dateFrom,
			DateTo: dateTo
			
		},
		success: function(result) {
			kendo.ui.progress($("#tabstrip"), false);
			if (result.ok){
				console.log(result);
				var rep_columns;
					rep_columns = [
					{
						field: "CompleteNumber",
						title: "Site Query Number",
						filterable: {
							multi: true,
							search: true,
							extra: false
						},
						width:	180,
						template: kendo.template("<a href='" + baseURL + "/app/nodes/#=RevDataID#' target='_blank'>#= CompleteNumber #</a>"),
						aggregates: ["count"],
						groupFooterTemplate: "Count: #=count#"
					},
					{
						field: "Revision",
						title: "Revision",
						filterable: {
							multi: true,
							search: true,
							extra: false
						},
						width:	70
					},
					{
						field: "OriginatorName",
						title: "Originator Name",
						filterable: {
							multi: true,
							search: true,
							extra: false
						},
						width:	150
					},
					{
						field: "ContractorCompanyKPODept",
						title: "Contractor Company / KPO Dept.",
						filterable: {
							multi: true,
							search: true,
							extra: false
						},
						width:	150
					},
					{
						field: "DateReceivedbyEngineering",
						title: "Date received by Engineering",
						width: 120,
						format: "{0:dd/MM/yyyy}",
						filterable: true,
						type: "date"
					},
					{
						field: "Priority",
						title: "Priority",
						filterable: {
							multi: true,
							search: true,
							extra: false
						},
						width:	50
					},
					{
						field: "SQAnswerPlannedCompletionDate",
						title: "SQ answer planned completion date",
						width: 120,
						format: "{0:dd/MM/yyyy}",
						filterable: true,
						type: "date"
					},
					{
						field: "Title",
						title: "Title",
						filterable: {
							operators: {
								string: {
									contains: "Contains",
									doesnotcontain: "Does not contain",
									isnotnullorempty: 'Has value',
									isnullorempty: 'Has no value'
								}
							},
							extra: false
						},
						width:	250
					},
					{
						field: "Discipline",
						title: "Discipline",
						filterable: {
							multi: true,
							search: true,
							extra: false
						},
						width:	100
					},
					{
						field: "KeyWords",
						title: "Key Words",
						filterable: {
							operators: {
								string: {
									contains: "Contains",
									doesnotcontain: "Does not contain",
									isnotnullorempty: 'Has value',
									isnullorempty: 'Has no value'
								}
							},
							extra: false
						},
						width:	100
					},
					{
						field: "Category",
						title: "Category",
						filterable: {
							multi: true,
							search: true,
							extra: false
						},
						width:	100
					},
					{
						field: "ResponseBy",
						title: "Response by",
						filterable: {
							multi: true,
							search: true,
							extra: false
						},
						width:	100
					},
					{
						field: "SentToDesignCompany",
						title: "Sent to Design Company",
						filterable: {
							operators: {
								string: {
									contains: "Contains",
									doesnotcontain: "Does not contain",
									isnotnullorempty: 'Has value',
									isnullorempty: 'Has no value'
								}
							},
							extra: false
						},
						width:	100
					},
					{
						field: "ReceivedFromDesignCompany",
						title: "Received from Design Company",
						filterable: {
							operators: {
								string: {
									contains: "Contains",
									doesnotcontain: "Does not contain",
									isnotnullorempty: 'Has value',
									isnullorempty: 'Has no value'
								}
							},
							extra: false
						},
						width:	100
					},
					{
						field: "ApprovedBy",
						title: "Approved by",
						filterable: {
							multi: true,
							search: true,
							extra: false
						},
						width:	150
					},
					{
						field: "Status",
						title: "Status",
						filterable: {
							multi: true,
							search: true,
							extra: false
						},
						width:	100
					},
					{
						field: "EngineeringResponseDate",
						title: "Engineering response date",
						filterable: {
							operators: {
								string: {
									contains: "Contains",
									doesnotcontain: "Does not contain",
									isnotnullorempty: 'Has value',
									isnullorempty: 'Has no value'
								}
							},
							extra: false
						},
						width:	120
					},
					{
						field: "MasSQAName",
						title: "SQ Answer",
						filterable: {
							operators: {
								string: {
									contains: "Contains",
									doesnotcontain: "Does not contain",
									isnotnullorempty: 'Has value',
									isnullorempty: 'Has no value'
								}
							},
							extra: false
						},
						width:	150,
						template: kendo.template("#if(MasSQAID != null){# <a href='" + baseURL + "/app/nodes/#=MasSQAID#' target='_blank'>#= MasSQAName #</a> #}#")
					},
					{
						field: "RefWKPSOW",
						title: "Ref to WKP/ SOW",
						filterable: {
							operators: {
								string: {
									contains: "Contains",
									doesnotcontain: "Does not contain",
									isnotnullorempty: 'Has value',
									isnullorempty: 'Has no value'
								}
							},
							extra: false
						},
						width:	150
					},
					{
						field: "Comments",
						title: "TL No./ Comments",
						filterable: {
							operators: {
								string: {
									contains: "Contains",
									doesnotcontain: "Does not contain",
									isnotnullorempty: 'Has value',
									isnullorempty: 'Has no value'
								}
							},
							extra: false
						},
						width:	150
					}
					
					];
				
				$('#data').kendoGrid({
					//toolbar: ["excel"],
					toolbar: ["excel"],
					/*search: {
						fields : [
							"Title", "OriginatorName"
						]
					},*/
					excelExport: function(e) {
						e.preventDefault();
						var workbook = e.workbook;
						
						var data = e.data
						var sheet = workbook.sheets[0];
						var urlPrefix = window.location.protocol + "//" + window.location.host + window.location.pathname;
						var linkIndex = 0
						//if (document.querySelector('input[name="report_type"]:checked').value === 'short') {linkIndex = 0;};
						/*for (var i = 1; i < sheet.rows.length; i++) {
							var row = sheet.rows[i];
							// we create a formula hyperlink
							row.cells[1].formula = '=HYPERLINK("' + urlPrefix +'/open/'+data[i-1].DataID+'","' + row.cells[1].value + '")';
							// We set the color property as blue, underlined and right aligned to make it look like a link
							row.cells[1].format = '[Blue]';
							row.cells[1].underline = true;
							row.cells[1].textAlign = 'right';
							for (var cellIndex = 0; cellIndex < row.cells.length; cellIndex ++) {
								var cell = row.cells[cellIndex];
								if(cell.value && cell.value.toString().indexOf("<br/>") >= 0){
									cell.value = cell.value.replace("<br/>", "\n");
									cell.wrap = true;
								}
							}
						}*/
						for (var i = 1; i < sheet.rows.length; i++) {
							var row = sheet.rows[i];
							// we create a formula hyperlink
							row.cells[linkIndex].formula = '=HYPERLINK("' + urlPrefix +'/open/'+data[i-1].RevDataID+'","' + row.cells[linkIndex].value + '")';
							// We set the color property as blue, underlined and right aligned to make it look like a link
							row.cells[linkIndex].format = '[Blue]';
							row.cells[linkIndex].underline = true;
							row.cells[linkIndex].textAlign = 'right';
							for (var cellIndex = 0; cellIndex < row.cells.length; cellIndex ++) {
								var cell = row.cells[cellIndex];
								if(cell.value && cell.value.toString().indexOf("<br/>") >= 0){
									cell.value = cell.value.replace("<br/>", "\n");
									cell.wrap = true;
								}
							}
						}
						kendo.saveAs({
							dataURI: new kendo.ooxml.Workbook(workbook).toDataURL(),
							fileName: "SQ Register.xlsx"
						});
					},
					dataSource: {
						data: result.data,
						pageSize: result.data.length //10,
					},
					/*groupable: {
						showFooter: true
					},*/
					/*aggregate: [
						{ field: "ReviewPlan", aggregate: "average" },
						{ field: "ReviewOverdue", aggregate: "average" },
						{ field: "KPODocNumber", aggregate: "count" }
					],*/
					columns: rep_columns,
					filterable: true,
					sortable: true,
					/*pageable: {
						pageSize: 12
					}*/
					
					pageable: {
						pageSizes: true
					},
					detailTemplate: kendo.template($("#detailTemplate").html()), //return back
					/*detailInit: detailInit,
					detailExpand: detailExpand*/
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
}