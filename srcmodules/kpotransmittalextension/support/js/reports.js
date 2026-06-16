$(document).ready(function() {
	
	$("#dateFromRTV").kendoDatePicker({
					    format: "dd/MM/yyyy"
					});
	$("#dateToRTV").kendoDatePicker({
					    format: "dd/MM/yyyy"
					});

	 
	$('#tabstrip').kendoTabStrip({
		 animation: {
			 open: {
				 effects: 'fadeIn'
			 }
		 }
	 });
	 
	let checkbox = document.getElementById('repfull')
	if (checkbox){
		checkbox.checked = true;
	}
	//getting user list
	$.ajax( {
		url: baseURL + '?func=kpotransext.GetEDPMUsers',
		dataType: 'json',
		success: function(result) {
			console.log(result);
			for (i = 0; i < result.values.length; i++)
				//result.DicrionaryGridData[i].text = result.DicrionaryGridData[i].Attr_Code + ' - ' + result.DicrionaryGridData[i].Attr_Description
			$('#employee').kendoComboBox({
				dataTextField: 'LastName',
				dataValueField: 'userID',
				dataSource: result.values,
				filter: 'contains',
				suggest: true
			});
		},
		error: function(result) {
			console.log(result);
		}
	});
	$.ajax({
		url: baseURL + '?func=kpodictionaries.GetCurrentDictionaryData&currentDictionaryID=50010&limit=1000&page=1',
		dataType: 'json',
		success: function(result) {
			for (i = 0; i < result.DicrionaryGridData.length; i++)
				//result.DicrionaryGridData[i].text = result.DicrionaryGridData[i].Attr_Code + ' - ' + result.DicrionaryGridData[i].Attr_Description
			$('#project1, #project2, #project3, #project4, #project5').kendoComboBox({
				dataTextField: 'Attr_Description',
				dataValueField: 'Attr_RecordID',
				dataSource: result.DicrionaryGridData,
				filter: 'contains',
				suggest: true
			});
		},
		error: function(result) {
			console.log(result);
		}
	});
	
	$.ajax({
		url: baseURL + '?func=kpodictionaries.GetCurrentDictionaryData&currentDictionaryID=50004&limit=1000&page=1',
		dataType: 'json',
		success: function(result) {
			for (i = 0; i < result.DicrionaryGridData.length; i++)
				//result.DicrionaryGridData[i].text = result.DicrionaryGridData[i].Attr_Code + ' - ' + result.DicrionaryGridData[i].Attr_Description
			$('#ponumber').kendoComboBox({
				dataTextField: 'Attr_Code',
				dataValueField: 'Attr_RecordID',
				dataSource: result.DicrionaryGridData,
				filter: 'contains',
				suggest: true
			});
		},
		error: function(result) {
			console.log(result);
		}
	});
	
	$.ajax({
		url: baseURL + '?func=kpodictionaries.GetCurrentDictionaryData&currentDictionaryID=50011&limit=1000&page=1',
		dataType: 'json',
		success: function(result) {
			for (i = 0; i < result.DicrionaryGridData.length; i++)
				//result.DicrionaryGridData[i].text = result.DicrionaryGridData[i].Attr_Code + ' - ' + result.DicrionaryGridData[i].Attr_Description
			$('#supplier1').kendoComboBox({
				dataTextField: 'Attr_Description',
				dataValueField: 'Attr_RecordID',
				dataSource: result.DicrionaryGridData,
				filter: 'contains',
				suggest: true
			});
		},
		error: function(result) {
			console.log(result);
		}
	});
	
	$('#run1').kendoButton({
		click: run1
	});
	
	/*$('#run2').kendoButton({
		click: run2
	});*/
	
	$('#run3').kendoButton({
		click: run3
	});
	
	$('#run4').kendoButton({
		click: run4
	});
	
	$('#run5').kendoButton({
		click: run5
	});
	$('#EmpRun').kendoButton({
		click: EmpRun
	});
	 
 });

function run1() {
	if ($('#project1').data('kendoComboBox').value() == '') {
		kendo.alert('Please select "Project"');
		$('.k-dialog-title').html('Mandatory parameter');
		return;
	}
	kendo.ui.progress($("#tabstrip"), true);
	$.ajax({
		url: baseURL + '?func=kpotransext.getRepDataOverallProject',
		dataType: 'json',
		data: {
			projectDictVal: $('#project1').data('kendoComboBox').value()
		},
		success: function(result) {
			kendo.ui.progress($("#tabstrip"), false);
			$('#total').html(result.data.total);
			$('#uploaded').html(result.data.total - result.data.placeholders);
			$('#placeholders').html(result.data.placeholders);
			$('#code145F').html(result.data.code145F);
			$('#code236').html(result.data.code236);
			$('#active').html(result.data.documentsActive.length);
			$('#late').html(result.data.documentsLate.length);
			$('#started').html(result.data.documentsStarted.length);
			$('#notstarted').html(result.data.documentsActive.length - result.data.documentsStarted.length);
			
			$("#chart-by-stages").kendoChart({
				title: {
					text: "Documents Overdue by Approval Stages"
				},
				legend: {
					position: "bottom"
				},
				seriesDefaults: {
					type: "column"
				},
				series: [{
					name: "Waiting Documents",
					data: [result.data.placeholders + result.data.code236]
				}, {
					name: "Review",
					data: [result.data.reviewerDocs.length]
				}, {
					name: "Consolidation",
					data: [result.data.focalDocs.length]
				}, {
					name: "Aproval",
					data: [result.data.approverDocs.length]
				}],
				valueAxis: {
					labels: {
						format: "{0}"
					},
					line: {
						visible: false
					},
					axisCrossingValue: 0
				},
				categoryAxis: {
					//categories: [2002, 2003, 2004, 2005, 2006, 2007, 2008, 2009, 2010, 2011],
					line: {
						visible: false
					},
					labels: {
						padding: {top: 135}
					}
				},
				tooltip: {
					visible: true,
					format: "{0}",
					template: "#= series.name #: #= value #"
				}
			});
			
			
			var disciplines = Object.keys(result.data.disciplineDocuments);
			var active = [];
			var overdue = [];
			var started = [];
			
			for (i = 0; i < disciplines.length; i++) {
				active.push(result.data.disciplineDocuments[disciplines[i]].docsActive.length);
				overdue.push(result.data.disciplineDocuments[disciplines[i]].docsLate.length);
				started.push(result.data.disciplineDocuments[disciplines[i]].docsStarted.length);
			}
							
			$("#chart-by-discip").kendoChart({
				title: {
					text: "Document Status by Disciplines"
				},
				legend: {
					position: "bottom"
				},
				seriesDefaults: {
					type: "bar",
					stack: true
				},
				series: [{
					name: "Active",
					data: active,
					color: "#a0a700"
				}, {
					name: "Overdue",
					data: overdue,
					color: "#d00d0d"
				}, {
					name: "Started",
					data: started,
					color: "#f3c700"
				}],
				valueAxis: {
					//max: 180,
					line: {
						visible: false
					},
					minorGridLines: {
						visible: true
					}
				},
				categoryAxis: {
					categories: disciplines,
					majorGridLines: {
						visible: false
					}
				},
				tooltip: {
					visible: true,
					template: "#= series.name #: #= value #"
				}
			});
			
			
			$("#data1").show();
			$("#charts").show();
		},
		error: function(result) {
			console.log(result);
			kendo.ui.progress($("#tabstrip"), false);
		}
	});
}

/*function run1() {
	if ($('#project1').data('kendoComboBox').value() == '') {
		kendo.alert('Please select "Project"');
		$('.k-dialog-title').html('Mandatory parameter');
		return;
	}
	
	$.ajax({
		url: baseURL + '?func=kpotransext.getRepDataOverallStatus',
		dataType: 'json',
		data: {
			projectDictVal: $('#project1').data('kendoComboBox').value(),
			supplierDictVal: $('#supplier1').data('kendoComboBox').value()
		},
		success: function(result) {
			if (result.ok){
				$('#data1').kendoGrid({
					toolbar: ["excel"],
					excelExport: function(e) {
						e.preventDefault();
						var workbook = e.workbook;
						kendo.saveAs({
							dataURI: new kendo.ooxml.Workbook(workbook).toDataURL(),
							fileName: "OVERALL STATUS OF THE PROJECT DOCUMENTS.xlsx"
						});
					},
					dataSource: {
						data: result.data,
						aggregate: [
							{ field: "DocumentsReceived", aggregate: "sum" },
							{ field: "DocumentsDelayed", aggregate: "sum" },
							{ field: "DocumentsReview", aggregate: "sum" },
							{ field: "DocumentsApprove", aggregate: "sum" },
							{ field: "DocumentsReturned", aggregate: "sum" },
							{ field: "DocumentsCode1Code4Code6", aggregate: "sum" }
						]
					},
					columns: [{
						field: "Discipline",
						title: "Discipline",
						footerTemplate: "Total"
					}, {
						field: "DocumentsReceived",
						title: "Documents Received",
						footerTemplate: "#=sum#"
					}, {
						field: "DocumentsDelayed",
						title: "Documents Delayed",
						footerTemplate: "#=sum#"
					}, {
						field: "DocumentsReview",
						title: "Documents under KPO Review",
						footerTemplate: "#=sum#"
					}, {
						field: "DocumentsApprove",
						title: "Documents under KPO Focal Point Review",
						footerTemplate: "#=sum#"
					}, {
						field: "DocumentsReturned",
						title: "Documents Returned for Review",
						footerTemplate: "#=sum#"
					}, {
						field: "DocumentsCode1Code4Code6",
						title: "Code 1/4/6",
						footerTemplate: "#=sum#"
					}]
				});
				
				if (result.data.length > 0) {
					$("#chart1").show();
					$("#chart1").kendoChart({
						title: {
							position: "bottom",
							text: "Project: " + $('#project1').data('kendoComboBox').text() + ($('#supplier1').data('kendoComboBox').text() == '' ? '' : ', Contractor/Vendor: ' + $('#supplier1').data('kendoComboBox').text())
						},
						legend: {
							visible: false
						},
						chartArea: {
							background: ""
						},
						seriesDefaults: {
							labels: {
								visible: true,
								background: "transparent",
								template: "#= category #: \n #= value#"
							}
						},
						series: [{
							type: "pie",
							startAngle: 150,
							data: [{
								category: "Documents Received",
								value: $('#data1').data('kendoGrid').dataSource._aggregateResult.DocumentsReceived.sum,
								color: "#9de219"
							},{
								category: "Documents Delayed",
								value: $('#data1').data('kendoGrid').dataSource._aggregateResult.DocumentsDelayed.sum,
								color: "#90cc38"
							},{
								category: "Documents under KPO Review",
								value: $('#data1').data('kendoGrid').dataSource._aggregateResult.DocumentsReview.sum,
								color: "#068c35"
							},{
								category: "Documents under KPO Focal Point Review",
								value: $('#data1').data('kendoGrid').dataSource._aggregateResult.DocumentsApprove.sum,
								color: "#006634"
							},{
								category: "Documents Returned for Review",
								value: $('#data1').data('kendoGrid').dataSource._aggregateResult.DocumentsReturned.sum,
								color: "#004d38"
							},{
								category: "Code 1/4/6",
								value: $('#data1').data('kendoGrid').dataSource._aggregateResult.DocumentsCode1Code4Code6.sum,
								color: "#033939"
							}]
						}],
						tooltip: {
							visible: true,
							format: "{0}"
						}
					});
				}
				else
					$("#chart1").hide();
			}
			else {
				console.log(result)
			}
		},
		error: function(result) {
			console.log(result);
		}
	});
}*/

/*function run2() {
	if ($('#project2').data('kendoComboBox').value() == '') {
		kendo.alert('Please select "Project"');
		$('.k-dialog-title').html('Mandatory parameter');
		return;
	}
	
	$.ajax({
		url: baseURL + '?func=kpotransext.getRepDataDocumentsProgress',
		dataType: 'json',
		data: {
			projectDictVal: $('#project2').data('kendoComboBox').value()
		},
		success: function(result) {
			if (result.ok){
				$('#data2').kendoGrid({
					toolbar: ["excel"],
					excelExport: function(e) {
						e.preventDefault();
						var workbook = e.workbook;
						kendo.saveAs({
							dataURI: new kendo.ooxml.Workbook(workbook).toDataURL(),
							fileName: "PROGRESS OF THE PROJECT DOCUMENTS.xlsx"
						});
					},
					dataSource: {
						data: result.data,
						aggregate: [
							{ field: "Total", aggregate: "sum" },
							{ field: "Approved", aggregate: "sum" },
							{ field: "InProgressMore", aggregate: "sum" },
							{ field: "InProgressLess", aggregate: "sum" },
							{ field: "NotStarted", aggregate: "sum" }
						]
					},
					columns: [{
						field: "Discipline",
						title: "Discipline",
						footerTemplate: "Total"
					}, {
						field: "Total",
						title: "Total",
						footerTemplate: "#=sum#"
					}, {
						field: "Approved",
						title: "Approved",
						footerTemplate: "#=sum#"
					}, {
						field: "InProgressMore",
						title: "In Progress > 50%",
						footerTemplate: "#=sum#"
					}, {
						field: "InProgressLess",
						title: "In Progress < 50%",
						footerTemplate: "#=sum#"
					}, {
						field: "NotStarted",
						title: "Not Started",
						footerTemplate: "#=sum#"
					}]
				});
				
				if (result.data.length > 0) {
					$("#chart2").show();
					$("#chart2").kendoChart({
						title: {
							position: "bottom",
							text: "Project: " + $('#project2').data('kendoComboBox').text()
						},
						legend: {
							visible: false
						},
						chartArea: {
							background: ""
						},
						seriesDefaults: {
							labels: {
								visible: true,
								background: "transparent",
								template: "#= category #: \n #= value#"
							}
						},
						series: [{
							type: "pie",
							startAngle: 150,
							data: [{
								category: "Approved",
								value: $('#data2').data('kendoGrid').dataSource._aggregateResult.Approved.sum,
								color: "#9de219"
							},{
								category: "In Progress > 50%",
								value: $('#data2').data('kendoGrid').dataSource._aggregateResult.InProgressMore.sum,
								color: "#90cc38"
							},{
								category: "In Progress < 50%",
								value: $('#data2').data('kendoGrid').dataSource._aggregateResult.InProgressLess.sum,
								color: "#068c35"
							},{
								category: "Not Started",
								value: $('#data2').data('kendoGrid').dataSource._aggregateResult.NotStarted.sum,
								color: "#006634"
							}]
						}],
						tooltip: {
							visible: true,
							format: "{0}"
						}
					});	
				}
				else
					$("#chart2").hide();
			}
			else {
				console.log(result)
			}
		},
		error: function(result) {
			console.log(result);
		}
	});
}*/

/*function run3() {
	if ($('#project3').data('kendoComboBox').value() == '') {
		kendo.alert('Please select "Project"');
		$('.k-dialog-title').html('Mandatory parameter');
		return;
	}
	
	$.ajax({
		url: baseURL + '?func=kpotransext.getRepDataEngineerReview',
		dataType: 'json',
		data: {
			projectDictVal: $('#project3').data('kendoComboBox').value()
		},
		success: function(result) {
			if (result.ok){
				$('#data3').kendoGrid({
					toolbar: ["excel"],
					excelExport: function(e) {
						e.preventDefault();
						var workbook = e.workbook;
						kendo.saveAs({
							dataURI: new kendo.ooxml.Workbook(workbook).toDataURL(),
							fileName: "DOCUMENT REVIEW PROGRESS FOR EACH ENGINEER (BAR CHART).xlsx"
						});
					},
					dataSource: {
						data: result.data
					},
					columns: [{
						field: "EnginnerName",
						title: "Engineer"
					}, {
						field: "Total",
						title: "Total amount of Documents to be Reviewed"
					}, {
						field: "NoComments",
						title: "No Comment"
					}, {
						field: "NotReviewed",
						title: "Not Reviewed"
					}, {
						field: "ClosedNoComments",
						title: "Closed no Comment"
					}, {
						field: "IsCommented",
						title: "Comment Made"
					}]
				});
				
				if (result.data.length > 0) {
					var i 
					var engineers = []
					var noComment = []
					var notRewiewed = []
					var closedNoComment = []
					var commentMade = []
					for (i = 0; i < result.data.length; i++) {
						engineers.push(result.data[i].EnginnerName);
						noComment.push(result.data[i].NoComments);
						notRewiewed.push(result.data[i].NotReviewed);
						closedNoComment.push(result.data[i].ClosedNoComments);
						commentMade.push(result.data[i].IsCommented);
					}
					$("#chart3").show();
					$("#chart3").kendoChart({
						title: {
							text: "Project: " + $('#project3').data('kendoComboBox').text()
						},
						legend: {
							visible: true
						},
						seriesDefaults: {
							type: "column"
						},
						series: [{
							name: "No Comment",
							stack: "Engineer",
							data: noComment
						},{
							name: "Not Reviewed",
							stack: "Engineer",
							data: notRewiewed
						},{
							name: "Closed no Comment",
							stack: "Engineer",
							data: closedNoComment
						},{
							name: "Comment Made",
							stack: "Engineer",
							data: commentMade
						}],
						seriesColors: ["#cd1533", "#d43851", "#dc5c71", "#e47f8f"],
						valueAxis: {
							line: {
								visible: false
							}
						},
						categoryAxis: {
							categories: engineers,
							majorGridLines: {
								visible: false
							}
						},
						tooltip: {
							visible: true,
							template: "#= value # - #= series.name #"
						}
					});	
				}
				else
					$("#chart3").hide();
			}
			else {
				console.log(result)
			}
		},
		error: function(result) {
			console.log(result);
		}
	});
}*/


function run4() {
	
	if ($('#project4').data('kendoComboBox').value() == '') {
		kendo.alert('Please select "Project"');
		$('.k-dialog-title').html('Mandatory parameter');
		return;
	}
	kendo.ui.progress($("#tabstrip"), true);
	$.ajax({
		url: baseURL + '?func=kpotransext.getRepDataEngineerReviewDocs',
		dataType: 'json',
		data: {
			projectDictVal: $('#project4').data('kendoComboBox').value()
		},
		success: function(result) {
			kendo.ui.progress($("#tabstrip"), false);
			if (result.ok){
				$('#data4').kendoGrid({
					toolbar: ["excel"],
					excelExport: function(e) {
						e.preventDefault();
						var workbook = e.workbook;
						kendo.saveAs({
							dataURI: new kendo.ooxml.Workbook(workbook).toDataURL(),
							fileName: "DOCUMENT REVIEW PROGRESS FOR EACH ENGINEER (LIST OF DOCUMENTS).xlsx"
						});
					},
					dataSource: {
						data: result.data,
						group: { field: "Discipline" }
					},
					columns: [/*{
						field: "EngineerName",
						title: "Engineer"
					},*/ {
						field: "DocName",
						title: "Document Number"
					}, {
						field: "Revision",
						title: "Revision Number"
					}, {
						field: "Title",
						title: "Document Title"
					}, {
						field: "TRMNumber",
						title: "Int. TRM Number"
					}, {
						field: "IssueReason",
						title: "Issue Purpose"
					}, {
						field: "DueDate",
						title: "Due by",
						format: "{0: dd/MM/yyyy}"
					}, {
						field: "DaysToGo",
						title: "Amount of Days to Go"
					}, {
						field: "Status",
						title: "Revision Status"
					}]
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
	} );
}

function run3() {
	if ($('#project3').data('kendoComboBox').value() == '') {
		kendo.alert('Please select "Project"');
		$('.k-dialog-title').html('Mandatory parameter');
		return;
	}
	kendo.ui.progress($("#tabstrip"), true);
	$.ajax({
		url: baseURL + '?func=kpotransext.getRepDataDocumentsData',
		dataType: 'json',
		data: {
			projectDictVal: $('#project3').data('kendoComboBox').value()
		},
		success: function(result) {
			kendo.ui.progress($("#tabstrip"), false);
			if (result.ok){
				console.log(result);
				$('#data3').kendoGrid({
					toolbar: ["excel"],
					excelExport: function(e) {
						e.preventDefault();
						var workbook = e.workbook;
						kendo.saveAs({
							dataURI: new kendo.ooxml.Workbook(workbook).toDataURL(),
							fileName: "DOCUMENTS DATA.xlsx"
						});
					},
					dataSource: {
						data: result.data
					},
					columns: [{
						field: "RESPONSIBLE_PERSON",
						title: "Responsible Person Name",
						width: 200
					}, {
						field: "DISCIPLINE",
						title: "Discipline",
						width:	200
					}, {
						field: "CompleteNumber",
						title: "KPO Document Number",
						width:	200
					}, {
						field: "Revision",
						title: "KPO Revision Number",
						width: 150
					}, {
						field: "PONumber",
						title: "PO Number",
						width:	100
					}, {
						field: "CON",
						title: "CoN",
						width:	80
					}, {
						field: "SupplierNumber",
						title: "Vendor Document Number",
						width: 150
					}, {
						field: "TitleEng",
						title: "Document Title (English)",
						width: 400
					}, {
						field: "TitleRus",
						title: "Document Title (Russian)",
						width: 400
					}, {
						field: "CreateDate",
						title: "Document/Placeholder Create Date",
						width: 200,
						format: "{0:dd/MM/yyyy H:mm}",
						type: "date"
					}, {
						field: "IssueDatePlan",
						title: "Document Issue Date (Plan)",
						width: 170,
						format: "{0:dd/MM/yyyy H:mm}",
						type: "date"
					}, {
						field: "IssueDateFact",
						title: "Document Issue Date (Fact)",
						width: 170,
						format: "{0:dd/MM/yyyy H:mm}",
						type: "date"
					}, {
						field: "VDR_NUMBER",
						title: "VDR Number",
						width: 100
					}, {
						field: "VDR_DATE",
						title: "VDR Date",
						width: 120,
						format: "{0:dd/MM/yyyy H:mm}",
						type: "date"
					}, {
						field: "STATUS_OF_REVIEW",
						title: "Status of Review",
						width: 150
					}, {
						field: "DAYS_OF_REVIEW_OWERDUE",
						title: "Days of Review Overdue",
						width: 100
					}, {
						field: "ReturnCode",
						title: "Return Code",
						width: 100
					}, {
						field: "RTV_NUMBER",
						title: "RTV Number",
						width: 100
					}, {
						field: "RTV_DATE",
						title: "RTV Date",
						width: 120,
						format: "{0:dd/MM/yyyy H:mm}",
						type: "date"
					}]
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

function run5() {
	/*if ($('#project5').data('kendoComboBox').value() == '') {
		kendo.alert('Please select "Project"');
		$('.k-dialog-title').html('Mandatory parameter');
		return;
	}*/
	$('#data5').empty();
	let dateFromn
	let dateTo
	kendo.ui.progress($("#tabstrip"), true);
	let dateFromFormat = $('#dateFromRTV').data('kendoDatePicker').value()
	if (dateFromFormat == null){dateFromFormat = ''}
	else {dateFromn = Intl.DateTimeFormat('en-Us').format(dateFromFormat)}
	let dateToFormat = $('#dateToRTV').data('kendoDatePicker').value()
	if (dateToFormat == null){dateToFormat = ''}
	else {dateTo = Intl.DateTimeFormat('en-Us').format(dateToFormat)}
	
	$.ajax({
		url: baseURL + '?func=kpotransext.getRepDataTransmittalData',
		dataType: 'json',
		data: {
			projectDictVal: $('#project5').data('kendoComboBox').value(),
			PODictVal: $('#ponumber').data('kendoComboBox').value(),
			DateFrom: dateFromn,
			DateTo: dateTo
			
		},
		success: function(result) {
			kendo.ui.progress($("#tabstrip"), false);
			if (result.ok){
				console.log(result);
				var rep_columns;
				if (document.querySelector('input[name="report_type"]:checked').value === 'short') {
					rep_columns = [
						{
							field: "Title",
							title: "Document Title (English)",
							filterable: true,
							//template: kendo.template("<a href='" + baseURL + "/open/#=DataID#' target='_blank'>#= Title #</a>"),
							width: 400
						},
						{
							field: "KPODocNumber",
							title: "KPO Document Number",
							filterable: true,
							//template: kendo.template("<a href='https://ecm2.kio.kz/otcs/cs.exe/open/#=DataID#' target='_blank'>#= KPODocNumber #</a>"),
							template: kendo.template("<a href='" + baseURL + "/open/#=DataID#' target='_blank'>#= KPODocNumber #</a>"),
							aggregates: ["count"],
							groupFooterTemplate: "Count: #=count#",
							//footerTemplate: "Count: #=count#",
							width:	200
						},
						{
							field: "Discipline",
							title: "Discipline",
							filterable: true,
							width:	200
						},
						{
							field: "LastRevision",
							title: "Latest Revision",
							filterable: true,
							width: 50
						},
						{
							field: "IssueReason",
							title: "Issue Reason",
							filterable: true,
							width: 150
						},
						{
							field: "ReturnCode",
							title: "Return Code",
							filterable: true,
							width: 100
						},
						{
							field: "VDRNumber",
							title: "VDR Number",
							//template: kendo.template("<a href='https://ecm2.kio.kz/otcs/cs.exe/open/#=VDRID#' target='_blank'>#= VDRNumber #</a>"),
							template: kendo.template("<a href='" + baseURL + "/open/#=VDRID#' target='_blank'>#= VDRNumber #</a>"),
							filterable: true,
							width: 100
						},
						{
							field: "ReviewStatus",
							title: "Status of Review",
							filterable: true,
							//template: kendo.template("#if(TaskListID != null){# <a href='https://ecm2.kio.kz/otcs/cs.exe/open/#=TaskListID#' target='_blank'>#= ReviewStatus #</a> #} else {# #= ReviewStatus# #} #"),
							template: kendo.template("#if(TaskListID != null){# <a href='" + baseURL + "/open/#=TaskListID#' target='_blank'>#= ReviewStatus #</a> #} else {# #= ReviewStatus# #} #"),
							width: 150
						},
						{
							field: "VDRDate",
							title: "VDR Date",
							width: 120,
							format: "{0:dd/MM/yyyy}",
							filterable: true,
							type: "date"
						},
						{
							field: "KPOTime",
							title: "Time spent in KPO",
							filterable: true,
							aggregates: ["average"],
							groupFooterTemplate: "Average: #=average#",
							//footerTemplate: "Average: #=average#",
							width: 160
						},
						{
							field: "RTVNumber",
							title: "RTV Number",
							filterable: true,
							//template: kendo.template("#if(RTVNumber != null){# <a href='https://ecm2.kio.kz/otcs/cs.exe/open/#=RTVID#' target='_blank'>#= RTVNumber #</a> #}#"),
							template: kendo.template("#if(RTVNumber != null){# <a href='" + baseURL + "/open/#=RTVID#' target='_blank'>#= RTVNumber #</a> #}#"),
							width: 100
						}
					];
				} else {
					rep_columns = [{
						field: "Discipline",
						title: "Discipline",
						filterable: true,
						width:	200
					}, {
						field: "KPODocNumber",
						title: "KPO Document Number",
						filterable: true,
						//template: kendo.template("<a href='https://ecm2.kio.kz/otcs/cs.exe/open/#=DataID#' target='_blank'>#= KPODocNumber #</a>"),
						template: kendo.template("<a href='" + baseURL + "/open/#=DataID#' target='_blank'>#= KPODocNumber #</a>"),
						aggregates: ["count"],
						groupFooterTemplate: "Count: #=count#",
						//footerTemplate: "Count: #=count#",
						width:	200
					}, {
						field: "RevisionNumber",
						title: "KPO Revision Number",
						filterable: true,
						width: 150
					}, {
						field: "LastRevision",
						title: "Latest Revision",
						filterable: true,
						width: 50
					}, {
						field: "BookNumber",
						title: "Book Number",
						filterable: true,
						width: 100
					}, {
						field: "PONumber",
						title: "PO Number",
						filterable: true,
						width:	100
					}, {
						field: "CON",
						title: "CoN",
						filterable: true,
						width:	80
					}, {
						field: "SupplierTransmittalNumber",
						title: "Supplier Transmittal Number",
						filterable: true,
						width: 150
					},
					{
						field: "VendorDocumentNumber",
						title: "Vendor Document Number",
						filterable: true,
						width: 150
					}, {
						field: "ProjectName",
						title: "Project Name (English)",
						filterable: true,
						width: 400
					},
					{
						field: "Title",
						title: "Document Title (English)",
						filterable: true,
						width: 400
					}, {
						field: "ProjectNameRU",
						title: "Project Name (Russian)",
						filterable: true,
						width: 400
					}, 
					{
						field: "TitleRU",
						title: "Document Title (Russian)",
						filterable: true,
						width: 400
					}, {
						field: "CreateDate",
						title: "Document/Placeholder Create Date",
						width: 200,
						format: "{0:dd/MM/yyyy}",
						filterable: true,
						type: "date"
					}, {
						field: "IssueReason",
						title: "Issue Reason",
						filterable: true,
						width: 150
					},
					{
						field: "IssueDatePlan",
						title: "Document Issue Date (Plan)",
						width: 170,
						format: "{0:dd/MM/yyyy}",
						filterable: true,
						type: "date"
					}, {
						field: "IssueDateFact",
						title: "Document Issue Date (Fact)",
						width: 170,
						format: "{0:dd/MM/yyyy}",
						filterable: true,
						type: "date"
					}, {
						field: "VDRNumber",
						title: "VDR Number",
						//template: kendo.template("<a href='https://ecm2.kio.kz/otcs/cs.exe/open/#=VDRID#' target='_blank'>#= VDRNumber #</a>"),
						template: kendo.template("<a href='" + baseURL + "/open/#=VDRID#' target='_blank'>#= VDRNumber #</a>"),
						filterable: true,
						width: 100
					}, {
						field: "VDRDate",
						title: "VDR Date",
						width: 120,
						format: "{0:dd/MM/yyyy}",
						filterable: true,
						type: "date"
					}, {
						field: "ReviewStatus",
						title: "Status of Review",
						filterable: true,
						//template: kendo.template("#if(TaskListID != null){# <a href='https://ecm2.kio.kz/otcs/cs.exe/open/#=TaskListID#' target='_blank'>#= ReviewStatus #</a> #} else {# #= ReviewStatus# #} #"),
						template: kendo.template("#if(TaskListID != null){# <a href='" + baseURL + "/open/#=TaskListID#' target='_blank'>#= ReviewStatus #</a> #} else {# #= ReviewStatus# #} #"),
						width: 150
					}, {
						field: "ReviewPlan",
						title: "Days of Review Plan",
						filterable: true,
						aggregates: ["average"],
						groupFooterTemplate: "Average: #=average#",
						//footerTemplate: "Average: #=average#",
						width: 160
					},{
						field: "TimeEnginReview",
						title: "Time required for engineering review",
						filterable: true,
						aggregates: ["average"],
						groupFooterTemplate: "Average: #=average#",
						//footerTemplate: "Average: #=average#",
						width: 160
					}, {
						field: "KPOTime",
						title: "Time spent in KPO",
						filterable: true,
						aggregates: ["average"],
						groupFooterTemplate: "Average: #=average#",
						//footerTemplate: "Average: #=average#",
						width: 160
					}, {
						field: "ReturnCode",
						title: "Return Code",
						filterable: true,
						width: 100
					}, {
						field: "RTVNumber",
						title: "RTV Number",
						filterable: true,
						//template: kendo.template("#if(RTVNumber != null){# <a href='https://ecm2.kio.kz/otcs/cs.exe/open/#=RTVID#' target='_blank'>#= RTVNumber #</a> #}#"),
						template: kendo.template("#if(RTVNumber != null){# <a href='" + baseURL + "/open/#=RTVID#' target='_blank'>#= RTVNumber #</a> #}#"),
						width: 100
					}, {
						field: "RTVDate",
						title: "RTV Date",
						width: 120,
						format: "{0:dd/MM/yyyy}",
						filterable: true,
						type: "date"
					}];
				}
				
				$('#data5').kendoGrid({
					toolbar: ["excel"],
					excelExport: function(e) {
						e.preventDefault();
						var workbook = e.workbook;
						
						var data = e.data
						var sheet = workbook.sheets[0];
						var urlPrefix = window.location.protocol + "//" + window.location.host + window.location.pathname;
						var linkIndex = 1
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
							row.cells[linkIndex].formula = '=HYPERLINK("' + urlPrefix +'/open/'+data[i-1].DataID+'","' + row.cells[linkIndex].value + '")';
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
							fileName: "REPORT.xlsx"
						});
					},
					dataSource: {
						data: result.data
					},
					groupable: {
						showFooter: true
					},
					/*aggregate: [
						{ field: "ReviewPlan", aggregate: "average" },
						{ field: "ReviewOverdue", aggregate: "average" },
						{ field: "KPODocNumber", aggregate: "count" }
					],*/
					columns: rep_columns,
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
}
function EmpRun() {
	/*if ($('#project5').data('kendoComboBox').value() == '') {
		kendo.alert('Please select "Project"');
		$('.k-dialog-title').html('Mandatory parameter');
		return;
	}*/
	$('#EmpData').empty();
	$.ajax({
		url: baseURL + '?func=kpotransext.getDocsForEmp',
		dataType: 'json',
		data: {
			userID: $('#employee').data('kendoComboBox').value()
		},
		success: function(result) {
			kendo.ui.progress($("#tabstrip"), false);
			if (result.ok){
				console.log(result);
				$('#EmpData').kendoGrid({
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
							row.cells[0].formula = '=HYPERLINK("' + urlPrefix +'/open/'+data[i-1].releaseID+'","' + row.cells[0].value + '")';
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
							fileName: "EMPLOYEE REPORT.xlsx"
						});
					},
					dataSource: {
						data: result.data
					},
					groupable: {
						showFooter: true
					},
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
							var factDays = dataItem.get("TimeEnginReview");
							var planDays = dataItem.get("ReviewPlan");
							if (factDays > planDays) {
								row.addClass("redrowcolor");
							}
						}
					},
					columns: [{
						field: "DocName",
						title: "Document Number",
						filterable: true,
						//template: kendo.template("<a href='https://ecm2.kio.kz/otcs/cs.exe/open/#=DataID#' target='_blank'>#= KPODocNumber #</a>"),
						template: kendo.template("<a href='" + baseURL + "/open/#=releaseID#' target='_blank'>#= DocName #</a>"),
						aggregates: ["count"],
						groupFooterTemplate: "Count: #=count#",
						//footerTemplate: "Count: #=count#",
						width:	200
					}, {
						field: "RevisionNumber",
						title: "KPO Revision Number",
						filterable: true,
						width: 50
					}, {
						field: "TitleEn",
						title: "Title En",
						filterable: true,
						width: 300
					}, {
						field: "TitleRu",
						title: "Title Ru",
						filterable: true,
						width: 300
					}, {
						field: "ProjectName",
						title: "Project Name",
						filterable: true,
						width:	200
					}, {
						field: "NodeName",
						title: "VDR Number",
						filterable: true,
						width:	150
					}, {
						field: "Name",
						title: "Task Name",
						filterable: true,
						width: 200
					},
					{
						field: "RoleCode",
						title: "Role",
						filterable: true,
						width: 50
					}, {
						field: "startDate",
						title: "Start Date",
						width: 100,
						format: "{0:dd/MM/yyyy}",
						filterable: true,
						type: "date"
					}, 	{
						field: "CompletedDate",
						title: "Completed Date",
						width: 100,
						format: "{0:dd/MM/yyyy}",
						filterable: true,
						type: "date"
					}, {
						field: "ReviewPlan",
						title: "Days of Review Plan",
						filterable: true,
						aggregates: ["average"],
						groupFooterTemplate: "Average: #=average#",
						//footerTemplate: "Average: #=average#",
						width: 50
					},{
						field: "TimeEnginReview",
						title: "Time required for engineering review",
						filterable: true,
						aggregates: ["average"],
						groupFooterTemplate: "Average: #=average#",
						//footerTemplate: "Average: #=average#",
						width: 50
					}, {
						field: "LastName",
						title: "Last Name",
						filterable: true,
						width: 100
					}, {
						field: "FirstName",
						title: "First Name",
						filterable: true,
						width: 100
					},	{
						field: "Title",
						title: "Position",
						filterable: true,
						width: 200
					},	{
						field: "MailAddress",
						title: "Mail",
						filterable: true,
						width: 200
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
}
