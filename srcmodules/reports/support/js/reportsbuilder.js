var reportsDataSource
var reportData

$(document).ready( function() {

	/*$("#removeButton").kendoButton({
		click: function() {
			$.ajax({
				url: baseURL,
				data: {
					func:"admin.removeLogo"
				},
				method: "POST",
				dataType: "json",
				success: function(res) {
					if (res.ok)
						$("#logoimgpicel").prop("src",res.fLogoFile);
					else
						console.log('Error: error ' + res.errMsg);

				},
				error: function(res) {
					console.log('Error: error ' + res);
				}
			});
		}
	});*/

	if (document.getElementById("logoimgpicel").src === "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=") {
		document.getElementById("removeLogoIcon").hidden = true;
	}
	else
		document.getElementById("removeLogoIcon").hidden = false;
	
	reportsDataSource = new kendo.data.DataSource({
		transport: {
			read: function(options) {
			  $.ajax({
				url: baseURL + "?func=admin.getReportsData",
				dataType: "json",
				success: function(result) {
					if (result.ok)
						options.success(result.reportsData.reports);
					else
						alert("Error! See console log.");
						console.log(result.errMsg);
				},
				error: function(result) {
				  options.error(result);
				}
			  });
			}
		},
		pageSize: 25,
		schema: {
			model: {
				fields: [
					{
						field: "Id",
						title: lID
					},
					{   field: "Title",
						title: lTitle,
					},
					{   field: "ExcelExport",
						title: lAllowExportToExcel,
					},
					{   field: "PDFExport",
						title: lAllowExportToPDF,
					},
					{   field: "PageSize",
						title: lPageSizeToDisplay,
					},
					{   field: "AccessAll",
						title: lAvailableToAll,
					}
				]
			}
		}
	});
	reportsDataSource.fetch();

	$("#reports").kendoGrid({
		dataSource: reportsDataSource,
		columns: [
			{   field: "Title",
				title: lTitle,
				template: "<b>#=Title#</b>"
			},
			{   field: "ExcelExport",
				title: lAllowExportToExcel,
				template: function(e) {
					return  e.ExcelExport ? '<img src="/img/reports/img/apply16.png">' : '<img src="/img/reports/img/reject16.png">'
				}
			},
			{   field: "PDFExport",
				title: lAllowExportToPDF,
				template: function(e) {
					return  e.PDFExport ? '<img src="/img/reports/img/apply16.png">' : '<img src="/img/reports/img/reject16.png">'
				}
			},
			{   field: "PageSize",
				title: lPageSizeToDisplay,
			},
			{   field: "AccessAll",
				title: lAvailableToAll,
				template: function(e) {
					return  e.AccessAll ? '<img src="/img/reports/img/apply16.png">' : '<img src="/img/reports/img/reject16.png">'
				}
			},
			{	template: function(e) {
					return '<button class="k-primary k-button" onclick="editReport(' + e.Id + ')">' + lEditReport + '</button><button class="k-primary k-button" onclick="removeReport(' + e.Id + ')">' + lDelete + '</button>';
				}
			}
		],
		pageable: true,
		resizable: true
	});

	$("#addReport").kendoButton();
	$("#importReport").kendoButton();
	$("#files").kendoUpload({
		multiple: false,
		validation: {
			allowedExtensions: [".rep"],
		}
	});
	
	$("#replogofile").kendoUpload({
		async: {
			autoUpload: false
		},
		multiple: false,
		validation: {
			allowedExtensions: [".png"],
		},
		select: function(e) {
			var file = e.files[0].rawFile;
			if (file) {
				var reader = new FileReader();
				reader.onloadend = function () {
					$("#logoimgpicel").prop("src",this.result);
					var fileInfoImg = this.result;
					$.ajax({
						url: baseURL,
						data: {
							func:"admin.saveImgFile",
							filePath: fileInfoImg
						},
						method: "POST",
						dataType: "json",
						success: function(res) {
							if (res.ok == false) {
								console.log('Error: error ' + res.errMsg);
							}
						},
						error: function(res) {
							console.log('Error: error ' + res);
						}
					});
				
				};
				
				reader.readAsDataURL(file);
				
				document.getElementById("removeLogoIcon").hidden = false;
			}
		}
	});

});

function getReportData(id) {
	var reportsData = reportsDataSource.data();
	for (var i = 0; i < reportsData.length; i++) {
		if (reportsData[i].Id == id)
			return reportsData[i];
	}
}

function editReport(id) {
	
	reportData = getReportData(id);
	var dialogEditReport = "";
	dialogEditReport += "<div id='dialogBody'>";
	dialogEditReport += "<div id='toolbarB'></div>";
	dialogEditReport += "<div style='padding:0 20px 0 20px; overflow:auto'><table>";
	dialogEditReport += "<tr>" +
		"<td width='100px'>" +
			"<b>" + lTitle + "</b>" +
		"</td><td width='460px'>" +
			"<input class='k-textbox' type='text' id='title' value='" + reportData.Title + "' style='width:450px'>" +
		"</td>" +
		"<td width='150px'>" +
			"<b>" + lPageSizeToDisplay + "</b>" +
		"</td>" +
		"<td width='50px'>" +
			"<input class='k-textbox' type='text' id='pageSize' value='" + reportData.PageSize + "' style='width:50px'>" +
		"</td>" + 
	"</tr>" +
	"<tr>" +
		"<td>" +
			"<b>" + lAfterRenderingScriptTranslate + "</b>" +
		"</td>" +
		"<td>" +
			"<textarea id='AfterRenderingScript' class='k-textbox max-width' style='height:100px;width:450px'>" + ( ( reportData.AfterRenderingScript ) ? reportData.AfterRenderingScript : '' ) + "</textarea>" +
		"</td>" +
		"<td width='100px'>" +
			"<b>" + lTemplateGroupTranslate + "</b>" +
		"</td>" + 
		"<td width='100px'>" +
			"<input class='k-textbox' type='text' id='templateGroup' value='" + reportData.templateGroup + "' style='width:450px'></td><td width='150px'>" +
		"</td>" + 
	"</tr>" +
	"<tr>" +
		"<td>" +
			"<b>" + lCustomCSSstyles + "</b>" +
		"</td>" +
		"<td>" +
			"<textarea id='CustomCSSstyles' class='k-textbox max-width' style='height:100px;width:450px'>" + ( ( reportData.CSSstyles ) ? reportData.CSSstyles : '' ) + "</textarea>" +
		"</td>" +
		"<td width='100px'>" +
			
		"</td>" + 
		"<td width='100px'>" +
			
		"</td>" + 
	"</tr>"
	dialogEditReport += "<tr><td width='100px'><b>" + lSQLQuery + "</b></td><td width='460px'><textarea id='sqlQuery' class='k-textbox max-width' style='height:100px;width:450px'>" + reportData.SQLQuery + "</textarea><td width='100px'><b>" + lRowTemplate + "</b></td><td width='460px'><textarea id='rowTemplate' class='k-textbox max-width' style='height:100px;width:450px'>" + ((reportData.RowTemplate == null) ? "" : reportData.RowTemplate) + "</textarea></td></tr>"
	dialogEditReport += "</table></div>";
	dialogEditReport += "<div style='padding:10px 20px 10px 20px'><table>";
	dialogEditReport += "<tr><td><b>" + lAllowExportToExcel + "</b></td><td><input type='checkbox' id='allowExcel'" + (reportData.ExcelExport ? "checked" : "") + "></td><td><b>" + lAllowExportToPDF + "</b></td><td><input type='checkbox' id='allowPDF'" + (reportData.PDFExport ? "checked" : "") + "></td><td><b>" + lAvailableToAll + "</b></td><td><input type='checkbox' id='accessAll'" + (reportData.AccessAll ? "checked" : "") + "></td></tr>"
	dialogEditReport += "</table></div>";
	dialogEditReport +=	"<div id='parameters'></div>"
	dialogEditReport +=	"<div id='columns'></div>"
	dialogEditReport +=	"<div id='access'></div>"
	dialogEditReport += "</div>";
	$("<div id='editReportDialog'" + (language == "iw_IL" ? "class='k-rtl'" : "") + "></div>").appendTo("body");
	$("#editReportDialog").kendoDialog({
		width: $('html')[0].clientWidth,
		height: $('html')[0].clientHeight,
		closable: true,
		title: lEditReport,
		modal: true,
		content: dialogEditReport,
		actions: [
			{
				text: lSave,
				action: function() {
					
					reportData.Title = $('#title').val();
					reportData.SQLQuery = $('#sqlQuery').val();
					reportData.PageSize = $('#pageSize').val();
					reportData.templateGroup = $('#templateGroup').val();
					reportData.AfterRenderingScript = $('#AfterRenderingScript').val();
					reportData.CSSstyles = $('#CustomCSSstyles').val();
					reportData.ExcelExport = $('#allowExcel').prop('checked');
					reportData.PDFExport = $('#allowPDF').prop('checked');
					reportData.AccessAll = $('#accessAll').prop('checked');
					reportData.RowTemplate = ($('#rowTemplate').val()=="null") ? "" : $('#rowTemplate').val();
					$.ajax({
						url: baseURL,
						method: "POST",
						dataType: "json",
						data: {
							func: "admin.saveReportData",
							reportData: JSON.stringify(reportData)
						},
						success: function(result) {
							if (result.ok) {
								reportsDataSource.read();
								//reportsDataSource.fetch();
								$("#editReportDialog").remove();
							}
							else
								alert("Error! See console log.");
								console.log(result.errMsg);
						},
						error: function(result) {
							alert("Error! See console log.");
							console.log(result);
						}
					});
				}
			},
			{
				text: lClose
			},
			{
				text: lFileSave,
				action: function () {
					reportData.Title = $('#title').val();
					reportData.SQLQuery = $('#sqlQuery').val();
					reportData.PageSize = $('#pageSize').val();
					reportData.ExcelExport = $('#allowExcel').prop('checked');
					reportData.PDFExport = $('#allowPDF').prop('checked');
					reportData.AccessAll = $('#accessAll').prop('checked');
					reportData.RowTemplate = ($('#rowTemplate').val()=="null") ? "" : $('#rowTemplate').val(); //$('#rowTemplate').val();

					var blob = new Blob([JSON.stringify(reportData)], {type: "text/plain;charset=utf-8"});
					kendo.saveAs({
						dataURI: blob,
						fileName: reportData.Title + ".rep"
					});
				}
			}
		],
		close: function(){
			$("#editReportDialog").remove();
		},
		open: function() {
			$("#editReportDialog").css("overflow", "auto");
			//parameters grid
			$("#parameters").kendoGrid({
				columns: [
					{ field: "Title", title: lTitle, template: "<b>#=Title#</b>" },
					{ field: "DataType", title: lDataType, editor: dataTypeDropDownEditorExtended, template: "#=DataType#" },
					{ field: "SQLDataList", title: lSQLQuery },
					{ field: "SQLTag", title: lSQLTag },
					{ field: "OrderNumber", title: lOrdering, editor: orderNumberNumericTextBox },
					{ command: [ { name: "Delete", text: lDelete, click: removeParameter, className: "k-primary k-button" } ] }
				],
				dataSource: {
					data: reportData.parameters,
					schema: {
						model: {
							id: "Id",
							fields: {
								ReportId: {
									nulable: false,
									defaultValue: id
								},
								Title: {
									nulable: false,
									validation: { required: true }
								},
								DataType: {
									nulable: false,
									validation: { required: true },
									defaultValue: "String"
								},
								SQLDataList: {
								},
								SQLTag: {
									nulable: false,
									validation: { required: true },
								},
								OrderNumber: {
									nulable: false,
									validation: {required: true }
								}
							}
						}
					}
				},
				editable: true,
				resizable: true,
				toolbar: kendo.template('<button class="k-primary k-button" onclick="addParameter()">' + lAddParameter + '</button>')
			});
			//parameters grid
			//columns grid
			$("#columns").kendoGrid( {
				columns: [
					{ field: "Title", title: lTitle, template: "<b>#=Title#</b>" },
					{ field: "MergeColumnTitle", title: lMergeColumnTitle },
					{ field: "DataType", title: lDataType, editor: dataTypeDropDownEditor, template: "#=DataType#" },
					{ field: "DataField", title: lDataField },
					{ field: "Template", title: lTemplate },
					{ field: "Aggregate", title: lAggregate, editor: aggregateDropDownEditor, template: "#=Aggregate#" },
					{ field: "FooterTemplate", title: lFooterTemplate },
					{ field: "GroupFooterTemplate", title: lGroupFooterTemplate },
					{ field: "GroupHeaderTemplate", title: lGroupHeaderTemplate },
					{ field: "OrderNumber", title: lOrdering, editor: orderNumberNumericTextBox },
					{ field: "Groupable", template: '<input type="checkbox" onclick="return false" #= Groupable ? \'checked="checked"\' : "" # class="chkbx" />', width: 110, editor:groupableEditor },
					{ field: "ColumnWidth", title: lColumnWidth, editor: columnWidthNumericTextBox },
					{ command: [ { name: "Delete", text: lDelete, click: removeColumn, className: "k-primary k-button" } ] }
				],
				dataSource: {
					data: reportData.columns,
					schema: {
						model: {
							id: "Id",
							fields: {
								ReportId: {
									nulable: false,
									defaultValue: id
								},
								Title: {
									nulable: false,
									validation: { required: true }
								},
								MergeColumnTitle: {
								},
								DataField: {
									nulable: false,
									validation: { required: true }
								},
								DataType: {
									nulable: false,
									validation: { required: true },
									defaultValue: "String"
								},
								Template: {
								},
								Aggregate: {
									defaultValue: "none"
								},
								FooterTemplate: {
								},
								GroupFooterTemplate: {
								},
								GroupHeaderTemplate: {
								},
								OrderNumber: {
									nulable: false,
									validation: {required: true }
								},
								ColumnWidth: {
								},
								Groupable: {
									type: "boolean"
								}
							}
						}
					}
				},
				editable: true,
				resizable: true,
				toolbar: kendo.template('<button class="k-primary k-button" onclick="addColumn()">' + lAddColumn + '</button>')
			});
			function groupableEditor( container, options ) {
				var guid = kendo.guid();
				$('<input class="k-checkbox" id="' + guid + '" type="checkbox" name="Groupable" data-type="boolean" data-bind="checked:Groupable">').appendTo(container);
				$('<label class="k-checkbox-label" for="' + guid + '">​</label>').appendTo( container );
			}
			//columns grid
			//access grid
			$("#access").kendoGrid({
				columns: [
					{ field: "UserOrGroupId", title: lUserOrGroup, template: function(e) { return getUserOrGroupName( e ) } },
					{ command: [ { name: "Delete", text: lDelete, click: removeAccess, className: "k-primary k-button" } ] }
				],
				dataSource: {
					data: reportData.access,
					schema: {
						model: {
							id: "Id",
							fields: {
								ReportId: {
									nulable: false,
									defaultValue: id
								},
								UserOrGroupId: {
									nulable: false,
								}
							}
						}
					}
				},
				editable: false,
				resizable: true,
				toolbar: kendo.template('<button class="k-primary k-button" onclick="addAccess(' + id + ')">' + lAddUserOrGroup + '</button>')
			});
			function groupableChange(e){
				console.log(">>>>>####");
			}
			//access grid
			//editors functions
			function dataTypeDropDownEditor(container, options) {
				$('<input required name="' + options.field + '"/>')
				.appendTo(container)
				.kendoDropDownList({
					dataSource: {
						data: [ "Number", "String", "Boolean", "Date", "DateTime" ]
					}
				});
			}
			function dataTypeDropDownEditorExtended(container, options) {
				$('<input required name="' + options.field + '"/>')
				.appendTo(container)
				.kendoDropDownList({
					dataSource: {
						data: [ "Number", "String", "StrLike", "Boolean", "Date", "SQLQuery", "SQL(By ID)" ]
					}
				});
			}
			
			function orderNumberNumericTextBox (container, options) {
				$('<input required name="' + options.field + '"/>')
				.appendTo(container)
				.kendoNumericTextBox();
				var tooltipElement = $('<span class="k-invalid-msg" data-for="' + options.field + '"></span>');
				tooltipElement.appendTo(container);
			}
			function columnWidthNumericTextBox (container, options) {
				$('<input name="' + options.field + '"/>')
				.appendTo(container)
				.kendoNumericTextBox();
			}
			function aggregateDropDownEditor(container, options) {
				$('<input required name="' + options.field + '"/>')
				.appendTo(container)
				.kendoDropDownList({
					dataSource: {
						data: [ "none", "average", "count", "max", "min", "sum" ]
					}
				});
			}
			//editors functions
		}
	});
}

//parameters functions
function addParameter() {
	var grid = $("#parameters").data("kendoGrid");
	grid.addRow();
}
function removeParameter(e) {
	e.preventDefault();
	var item = $("#parameters").data("kendoGrid").dataItem($(e.target).closest("tr"));
	$("#parameters").data("kendoGrid").removeRow($(e.target).closest("tr"));
	if (item.Id != "") {
		$.ajax({
			url: baseURL,
			method: "POST",
			dataType: "json",
			data: {
				func: "admin.removeParameterData",
				Id: item.Id
			},
			success: function(result) {
				if (result.ok) {
					$("#parameters").data("kendoGrid").removeRow(item);
				}
				else
					alert("Error! See console log.");
					console.log(result.errMsg);
			},
			error: function(result) {
				alert("Error! See console log.");
				console.log(result);
			}
		});
	}
}
//parameters functions
//columns functions
function addColumn() {
	var grid = $("#columns").data("kendoGrid");
	grid.addRow();
}
function removeColumn(e) {
	e.preventDefault();
	var item = $("#columns").data("kendoGrid").dataItem($(e.target).closest("tr"));
	$("#columns").data("kendoGrid").removeRow($(e.target).closest("tr"));
	if (item.Id != "") {
		$.ajax({
			url: baseURL,
			method: "POST",
			dataType: "json",
			data: {
				func: "admin.removeColumnData",
				Id: item.Id
			},
			success: function(result) {
				if (result.ok) {
					$("#columns").data("kendoGrid").removeRow(item);
				}
				else
					alert("Error! See console log.");
					console.log(result.errMsg);
			},
			error: function(result) {
				alert("Error! See console log.");
				console.log(result);
			}
		});
	}
}
//columns functions
//access function
function getUserOrGroupName(e) {
	var html = ""
	$.ajax({
		url: baseURL + '/api/v1/members/' + e.UserOrGroupId,
		type:"GET",
		dataType:"json",
		async: false,
		headers: { "OTCSTicket": llCookie },
		success: function(result) {
			if (result.data) {
				html = (result.data.type_name == "Group" ? "<img src='/img/2-guys.gif' />" : "<img src='/img/guy.gif' />") + "&nbsp&nbsp" + result.data.display_name;
			}
			else {
				console.log(result);
			}
		},
		error: function(result) {
			console.log(result);
		}
	});
	return html;
}
function addAccess(repId) {
	var userId, userName
	var grid = $("#access").data("kendoGrid");
	var w = window.open(baseURL + "?func=user.SelectUserDlg&formname=user&fieldprefix=u&title=" + encodeURIComponent(lAddUserOrGroup) + "&DisplayUserName",
		"","height=340,width=680,scrollbars=yes,resizable=yes,menubar=no");
	var timer = setInterval(function(){
		if(w.closed){
			clearInterval(timer);
			userId = $("#u_ID").val();
			userName = $("#u_Name").val();
			if (userId != undefined && userId != "") {
				grid.dataSource.insert( {ReportId: repId, UserOrGroupId: userId } );
				//grid.addRow(); //somethig actions to add row
				$("#u_ID").val("");
			}
		}
	});
}
function removeAccess(e) {
	e.preventDefault();
	var item = $("#access").data("kendoGrid").dataItem($(e.target).closest("tr"));
	$("#access").data("kendoGrid").removeRow($(e.target).closest("tr"));
	if (item.Id != "") {
		$.ajax({
			url: baseURL,
			method: "POST",
			dataType: "json",
			data: {
				func: "admin.removeAccessData",
				Id: item.Id
			},
			success: function(result) {
				if (result.ok) {
					$("#access").data("kendoGrid").removeRow(item);
				}
				else
					alert("Error! See console log.");
					console.log(result.errMsg);
			},
			error: function(result) {
				alert("Error! See console log.");
				console.log(result);
			}
		});
	}
}
//access function

function addReport() {
	var dialogAddReport = "";
	dialogAddReport += "<div id='dialogBody'>";
	dialogAddReport += "<div id='toolbarB'></div>";
	dialogAddReport += "<div style='padding:0 20px 0 20px; overflow:auto'><table>";
	dialogAddReport += "<tr>" +
		"<td width='100px'><b>" + lTitle + "</b></td>" +
		"<td width='460px'>" +
			"<input class='k-textbox' type='text' id='title' value='' style='width:450px'></td><td width='150px'>" +
			"<b>" + lPageSizeToDisplay + "</b>" +
		"</td>" +
		"<td width='50px'>" +
			"<input class='k-textbox' type='text' id='pageSize' value='' style='width:50px'>" +
		"</td>" +
	"</tr>" +
	"<tr>" +
		"<td width='100px'>" + "<b>" + lTemplateGroupTranslate + "</b>" + "</td>" +
		"<td width='460px'>" +
			"<input class='k-textbox' type='text' id='templateGroup' value='' style='width:450px'></td><td width='150px'>" +
		"</td>" +
		"<td width='50px'>" +
		"</td>" +
	"</tr>"
	dialogAddReport += "</table></div>";
	dialogAddReport += "<div style='padding:10px 20px 10px 20px'><table>";
	dialogAddReport += "<tr><td><b>" + lAllowExportToExcel + "</b></td><td><input type='checkbox' id='allowExcel'></td><td><b>" + lAllowExportToPDF + "</b></td><td><input type='checkbox' id='allowPDF'></td><td><b>" + lAvailableToAll + "</b></td><td><input type='checkbox' id='accessAll'></td></tr>"
	dialogAddReport += "</table></div>";
	$("<div id='addReportDialog'" + (language == "iw_IL" ? "class='k-rtl'" : "") + "></div>").appendTo("body");
	$("#addReportDialog").kendoDialog({
		width: 800,
		height: 300,
		closable: true,
		title: lAddReport,
		modal: true,
		content: dialogAddReport,
		actions: [
			{
				text: lSave,
				action: function() {
					var repData = new Object();
					
					repData.Title = $('#title').val();
					repData.PageSize = $('#pageSize').val();
					repData.templateGroup = $('#templateGroup').val();
					repData.ExcelExport = $('#allowExcel').prop('checked');
					repData.PDFExport = $('#allowPDF').prop('checked');
					repData.AccessAll = $('#accessAll').prop('checked');
					$.ajax({
						url: baseURL,
						method: "POST",
						dataType: "json",
						data: {
							func: "admin.addReportData",
							reportData: JSON.stringify(repData)
						},
						success: function(result) {
							if (result.ok) {
								reportsDataSource.read();
								//reportsDataSource.fetch();
								$("#addReportDialog").remove();
							}
							else
								alert("Error! See console log.");
								console.log(result.errMsg);
						},
						error: function(result) {
							alert("Error! See console log.");
							console.log(result);
						}
					});
				}
			},
			{
				text: lClose
			}
		],
		close: function(){
			$("#addReportDialog").remove();
		},
		open: function() {
		}
	});
}

function importReport() {
	var upload = $("#files").data("kendoUpload"), files = upload.getFiles();

	if (files.length == 0) return;

	var f = files[0];
	var start = 0;
	var stop = f.size;
	var reader = new FileReader();

	reader.onload = (function() {
		return function(e) {
			var reportData;
			var importData = JSON.parse(e.target.result);
			var reportsData = reportsDataSource.data();
			
			for (var i = 0; i < reportsData.length; i++) {
				if (reportsData[i].Title == importData.Title) {
					reportData = reportsData[i];
					break;
				}
			}
			if (reportData) {
				var dialogImportReport = "";
				dialogImportReport += "<div id='dialogBody'>" + mConfirmImport + "</div>";
				$("<div id='importReportDialog'" + (language == "iw_IL" ? "class='k-rtl'" : "") + "></div>").appendTo("body");
				$("#importReportDialog").kendoDialog({
					width: 300,
					height: 200,
					closable: false,
					title: lImportReport,
					modal: true,
					content: dialogImportReport,
					actions: [
						{
							text: lYes,
							action: function() {
								importReportData(reportData.Id, importData)
							}
						},
						{
							text: lNo
						}
					],
					close: function(){
						$("#importReportDialog").remove();
					},
					open: function() {
					}
				});
			}
			else {
				importReportData(0, importData)
			}
		};
	})(f);

	var blob = f.rawFile.slice(start, stop);
	//reader.readAsBinaryString(blob);
	reader.readAsText(blob, 'utf8');
}

function removeReport(id) {
	kendo.confirm("Are you sure to delete this template?")
	.done(function() {
		$.ajax({
			url: baseURL,
			method: "POST",
			dataType: "json",
			data: {
				func: "admin.removeReportData",
				Id: id
			},
			success: function(result) {
				if (result.ok) {
					reportsDataSource.read();
				}
				else
					alert("Error! See console log.");
					console.log(result.errMsg);
			},
			error: function(result) {
				alert("Error! See console log.");
				console.log(result);
			}
		});
	});
}

function importReportData(id, importData) {
	$.ajax({
		url: baseURL,
		method: "POST",
		dataType: "json",
		data: {
			func: "admin.importReportData",
			Id: id,
			importData: JSON.stringify(importData)
		},
		success: function(result) {
			if (result.ok) {
				reportsDataSource.read();
			}
			else
				alert("Error! See console log.");
				console.log(result.errMsg);
		},
		error: function(result) {
			alert("Error! See console log.");
			console.log(result);
		}
	});
}
