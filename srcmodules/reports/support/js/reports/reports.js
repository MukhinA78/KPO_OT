var reportsListDataSource
var model = {"fields": []}
var dateFormat;
var bound;

var logoImg64;

baseURLParts = baseURL.split("/");
imgURL = baseURLParts[0] + "//" + baseURLParts[2] + "/img";
kendo.pdf.defineFont({
	"DejaVu Sans"				: imgURL + "/kendoui/styles/fonts/DejaVu/DejaVuSans.ttf",
	"DejaVu Sans|Bold"			: imgURL + "/kendoui/styles/fonts/DejaVu/DejaVuSans-Bold.ttf",
	"DejaVu Sans|Bold|Italic"	: imgURL + "/kendoui/styles/fonts/DejaVu/DejaVuSans-Oblique.ttf",
	"DejaVu Sans|Italic"		: imgURL + "/kendoui/styles/fonts/DejaVu/DejaVuSans-Oblique.ttf"
});

var columnsConfigApp = angular.module('columnsConfigApp', []);
columnsConfigApp.controller( 'columnsConfigCtrl', function( $scope, $timeout, $controller ) {
	$scope.test = 'test';
	$scope.columnsData = [];
	$scope.up = function(index) {
		
		if (index == 0) {
			return;
		}
		let vi = $scope.columnsData[index];
		let viu = $scope.columnsData[index-1]
		
		$scope.columnsData[index] = viu;
		$scope.columnsData[index-1] = vi;
		
		let oldOrder = $scope.columnsData[index-1].OrderNumber;
		$scope.columnsData[index-1].OrderNumber = $scope.columnsData[index].OrderNumber;
		$scope.columnsData[index].OrderNumber = oldOrder;
		
		setTimeout(function(){$scope.$apply()});
	}
	$scope.down = function(index) {
		
		if (index == $scope.columnsData.length) {
			return;
		}
		let vi = $scope.columnsData[index];
		let viu = $scope.columnsData[index+1]
		
		$scope.columnsData[index] = viu;
		$scope.columnsData[index+1] = vi;
		
		let oldOrder = $scope.columnsData[index+1].OrderNumber;
		$scope.columnsData[index+1].OrderNumber = $scope.columnsData[index].OrderNumber;
		$scope.columnsData[index].OrderNumber = oldOrder;
				
		setTimeout(function(){$scope.$apply()});
	}
});

var reportsApp = (reportsApp)?reportsApp:{};
(function () {
	var body = {
		selectedReport: null,
		saveAsDialog: null,
		columnsConfigialog: null,
		parametersModel: {},
		currentUserID: gReportsVars.currentUserID,
		currentConfig: {},
		autoRun: false,
		defaultTemplateID: null,
		doAutoRun: () => {
			
			if (reportsApp.autoRun == "true") {
				
				window.location.autoRunInterval = window.setInterval(() =>{
					
					if (window.location.reportParametersLoaded) {
						window.clearInterval(window.location.autoRunInterval);
						$("#runReport").click();
					}
				}, 10);
			}
		},
		clearReportData: () => {
			
			if ($("#reportData").data("kendoGrid")) {
				
				$("#reportData").data("kendoGrid").destroy();
				$("#reportData").html("");
			}
		},
		
		showDeleteReportConfig: () => reportsApp.deleteCurrentConfigDialog.data("kendoDialog").open(),
		
		showSaveReportConfig: () => reportsApp.saveAsDialog.data("kendoDialog").open(),
		
		showColumnsConfig: () => reportsApp.columnsConfigDialog.data("kendoDialog").open(),
		
		showReportDialog: (title, funcGetContent, paramsGetContent, funcSaveData, paramsSaveData) => {
			let dialog = reportsApp.reportDialog.data("kendoDialog");
			dialog.title(title);
			reportsApp.reportDialog.saveFunc = funcSaveData;
			reportsApp.reportDialog.saveParams = JSON.parse(paramsSaveData).paramsSaveData;
			reportsApp.restController.getReportDialogContent(funcGetContent, paramsGetContent)
			.then(function(res) { 
				dialog.content(res)
			});
						
			dialog.open()
		},
		
		deleteCurrentConfigData: () => {
			
			return reportsApp.restController.deleteUserConfig()
			.then(function(res) {
				if(res.ok) {
					
					kendo.ui.progress($("#deleteCurrentConfigDialog"), false);
					$($("#savedConfigsList").data("kendoComboBox").input).val(null);
					reportsApp.dataSources.savedConfigsDataSource.read();
					reportsApp.deleteCurrentConfigDialog.data("kendoDialog").close();
				} else {
					
					kendo.ui.progress($("#deleteCurrentConfigDialog"), false);
					throw new Error(res.errMsg);
				}
			})
			.caught(function(err) {
				
				reportsApp.showError(err.message);
			})
		},
			
		saveReportConfigData: () => {
			
			reportsApp.fillParametersModel();
			var configName = $("#saveCurrentConfigAs").val();
			if (!configName) {
				
				reportsApp.showError("Name of config can't be empty.");
				return;
			}
			kendo.ui.progress($("#dialogSaveConfigAs"), true);
			reportsApp.currentConfig.name = configName;
			reportsApp.currentConfig.parameters = reportsApp.parametersModel;
			reportsApp.currentConfig.columns = null;
			
			let dataGrid = $("#reportData").data("kendoGrid");
			if (dataGrid) {
				
				let columnsData = {};
				let index = 0;
				dataGrid.columns.forEach((column) => {
					
					columnsData[index.toString()] = {
						width: column.width,
						title: column.title,
						index: index,
						hidden: (column.hidden) ? true: false
					};
					index++;
				});
				reportsApp.currentConfig.columns = columnsData;
			}
			
			var columnsConfigAppScope = angular.element($("#columnsConfigApp")).scope();
			reportsApp.currentConfig['columnsData'] = columnsConfigAppScope.columnsData;
			
			return reportsApp.restController.saveUserConfig()
			.then(function(res) {
				if(res.ok) {
					
					kendo.ui.progress($("#dialogSaveConfigAs"), false);
					reportsApp.dataSources.savedConfigsDataSource.read();
					reportsApp.saveAsDialog.data("kendoDialog").close();
				} else {
					
					kendo.ui.progress($("#dialogSaveConfigAs"), false);
					throw new Error(res.errMsg);
				}
			})
			.caught(function(err) {
				reportsApp.showError(err.message);
			})
		},
		
		addReportIdToConfig: (reportId) => {
			
			reportsApp.currentConfig.reportId = reportId;
		},
		
		addColumnCountToConfig: (columnCount) => {
			
			reportsApp.currentConfig.columnCount = columnCount;
		},
		
		loadConfig: (config) => {
			
			setTimeout(() => {
				
				reportsApp.currentConfig = config.Config;
				reportsApp.currentConfig.reportId = config.ReportId;
				
				if (reportsApp.currentConfig['columnsData']) {
					
					var columnsConfigAppScope = angular.element($("#columnsConfigApp")).scope();
					columnsConfigAppScope['columnsData'] = reportsApp.currentConfig['columnsData'];
					setTimeout(function() {columnsConfigAppScope.$apply();});
				}
				
				$("#reportsList").data("kendoComboBox").value(reportsApp.currentConfig.reportId);
				reportsApp.renderParameters(reportsApp.currentConfig.reportId, true);
				$("#columnCount").data("kendoComboBox").value(reportsApp.currentConfig.columnCount);
				$(".data-template").css("column-count", reportsApp.currentConfig.columnCount);
				reportsApp.clearReportData();
			}, 300)
			
		},
		
		showError: (errMsg) => {
			let dialog = $("#errorDialog").kendoDialog({
				title: "Error",
				content: `ERROR! ${errMsg}.`
			});
			dialog.data("kendoDialog").open();
		},
		
		showMessage: (title, msg) => {
			let dialog = $("#errorDialog").kendoDialog({
				title: title,
				content: msg
			});
			dialog.data("kendoDialog").open();
		},
		
		renderParameters: (repId, isLoadConfig = false) => {
			
			reportsApp.selectedReport = repId;
			reportsApp.parametersModel = {};
			return reportsApp.restController.getReportParameters(repId)
			.then((result) => {
				
				
				if (!result.ok) {
					throw new Error(result.errMsg)
				}
				if (!isLoadConfig) {
					
					reportsApp.parametersModel.fields = result.fields;
				} else {
					
					reportsApp.parametersModel = reportsApp.currentConfig.parameters;
				}
				
				var columnsConfigAppScope = angular.element($("#columnsConfigApp")).scope();
				columnsConfigAppScope.columnsData = (columnsConfigAppScope.columnsData.length > 0) ? columnsConfigAppScope.columnsData : result.columns.data;
				columnsConfigAppScope.$apply()
				
				$("#clearFiltersBtn").remove();
				_.remove(reportsApp.parametersModel.fields, obj => obj.id=="clearFiltersBtn");
				
				reportsApp.parametersModel.fields.push({
					id:"clearFiltersBtn",
					type:"button", 
					css:"k-primary k-button", 
					value:"Clear filters"});
					
				var viewModel = kendo.observable(reportsApp.parametersModel);
				kendo.bind($("#parameters"), viewModel);
				
				if ($('select[data-role="multiselect"]').length > 0) {
					
					$(".data-template").css("column-count", 1);
					$('select[data-role="multiselect"]').each(function() {
						
						$(this).parent().parent().css('height', 'unset');
						$(this).parent().parent().css('padding-bottom', '3px');
					});
				}
				reportsApp.fillParametersModel(isLoadConfig);
				$("#clearFiltersBtn").unbind("click");
				$("#clearFiltersBtn").on("click", () => reportsApp.clearFilters());
				$("#runReport").unbind("click");
				$("#runReport").on("click", () => reportsApp.runReports());
				$("#saveReportConfig").unbind("click");
				$("#saveReportConfig").on("click", () => reportsApp.showSaveReportConfig());
				$("#deleteReportConfig").unbind("click");
				$("#deleteReportConfig").on("click", () => reportsApp.showDeleteReportConfig());
				$("#columnsConfig").unbind("click");
				$("#columnsConfig").on("click", () => reportsApp.showColumnsConfig());
				
				window.location.reportParametersLoaded = true;
			})
			.caught((err) => {
				console.log(err.message);
			})
		},
		
		clearFilters: () => {
			
			var elements = $("#parameters input.field:visible, #parameters select");
			elements.each((index) => {
				element = elements[index];
				$(element).val(null);
			})
		},
		
		runReports: () => {
			
			var stop = false;
			var stopInt = false;
			var stopMult = false;
			var validator = $("#parameters").kendoValidator().data("kendoValidator");
			reportsApp.fillParametersModel();
			if (validator.validate()) {
				
				stop = false;
				var columnsConfigAppScope = angular.element($("#columnsConfigApp")).scope();
				reportsApp.parametersModel['userColumnsData'] = columnsConfigAppScope.columnsData;
				
				if ($("#reportData").data("kendoGrid")) {
					reportsApp.clearReportData();
				}
				if (!stop && !stopInt && !stopMult) {
					
					reportsApp.parametersModel.replacedTags= gReportsVars.replacedTags;
					reportsApp.prepareReportSettings(reportsApp.selectedReport, reportsApp.parametersModel);
					reportsApp.showLoading(document.body);
				} else if (stop) {
					
					kendo.alert(lFillDates);
					$(".k-dialog-title").html(lFillParameters);
				} else if (stopInt) {
					
					kendo.alert(lFillNumbers);
					$(".k-dialog-title").html(lFillParameters);
				} else if (stopMult) {
					kendo.alert('Please select at least one value in multiselect field');
					$(".k-dialog-title").html(lFillParameters);
				}
			}
		},
		
		fillParametersModel: (isLoadConfig = false) => {
			
			var i = 0;
			var loadedValue = null;
			var elements = $("#parameters input.field:visible, #parameters select");
			elements.each((index) => {
				element = elements[index];
				if (isLoadConfig) {
					
					loadedValue = reportsApp.parametersModel.fields[i].value;
				}
				
				if (reportsApp.parametersModel.fields[i].date) {
					
					if (!isLoadConfig) {
						
						if ($(element).data("kendoDatePicker") && $(element).data("kendoDatePicker").value() != null) {
							
							var date = $(element).data("kendoDatePicker").value();
							var d = (date.getDate().toString().length == 1) ? '0'+ date.getDate() : date.getDate();
							var m = ((date.getMonth() + 1).toString().length == 1) ? '0'+ (date.getMonth() + 1) : date.getMonth() + 1;
							reportsApp.parametersModel.fields[i].realValue = 
								d + "/" + m + "/" + date.getFullYear()
							reportsApp.parametersModel.fields[i].value = 
								"D/" + date.getFullYear() + "/" + (date.getMonth() + 1) + "/" + date.getDate() + ":0:0:0";
						} else {
							//stop = true;
							reportsApp.parametersModel.fields[i].value = 
							(isLoadConfig) ? 
								reportsApp.currentConfig.Config.parameters.fields[i].value : null;
						}
					} else {
						$(element).val(reportsApp.parametersModel.fields[i].realValue);
					}
				} else if (reportsApp.parametersModel.fields[i].number) {
					
					if ($(element).attr("aria-valuenow")) {
						
						reportsApp.parametersModel.fields[i].value = $(element).attr("aria-valuenow");
					}
					else {
						//stopInt = true;
						reportsApp.parametersModel.fields[i].value = (isLoadConfig) ? reportsApp.currentConfig.Config.parameters.fields[i].value : null;;
					}
				}
				else if (reportsApp.parametersModel.fields[i].boolean) {
					if (!isLoadConfig) {
						reportsApp.parametersModel.fields[i].value = $(element).prop("checked");
					} else {
						
						$(element).prop("checked", loadedValue)
					}
				} else if (reportsApp.parametersModel.fields[i].sqlDataList) {
					
					if (!isLoadConfig) {
						
						reportsApp.parametersModel.fields[i].value = $(element).val();
						//$(element).parent().next().data("kendoComboBox").value();
					} else {
						
						$(element).val(loadedValue);
					}
				} else if (reportsApp.parametersModel.fields[i].sqlDataListByID) {
					
					let id, val = $(element).val();
					if (!isLoadConfig) {
						for (data of reportsApp.parametersModel.fields[i].dataList) {
							if (data.text == val) {
								id = data.value;
								break;
							}
						}
						reportsApp.parametersModel.fields[i].value = id;
						//$(element).parent().next().data("kendoComboBox").value();
					} else {
						
						$(element).val(loadedValue);
					}
				} else if (reportsApp.parametersModel.fields[i].sqlDataMult) {
					//if ($(this).data("kendoMultiSelect").value().length < 1)
					//	stopMult = true
					if (!isLoadConfig) {
						reportsApp.parametersModel.fields[i].value = $(element).data("kendoMultiSelect").value();
					} else {
						
						$(element).val(loadedValue);
					}
				} else {
					
					if (!isLoadConfig && reportsApp.currentConfig && reportsApp.currentConfig.Config && reportsApp.currentConfig.Config.parameters && reportsApp.currentConfig.Config.parameters.fields) {
						
						reportsApp.parametersModel.fields[i].value = reportsApp.currentConfig.Config.parameters.fields[i].value;
					} else if (isLoadConfig) {
						
						$(element).val(loadedValue);
					} else {
						
						reportsApp.parametersModel.fields[i].value = $(element).val();
					}
				}
				i++;
			});
		},
		
		prepareReportSettings: (repId, model) => {
			$.ajax({
				url: baseURL,
				method: "POST",
				dataType: "json",
				data: {
					func: "reports.getReportSettings",
					Id: repId,
					model: JSON.stringify(model)
				},
				success: (result) => {
					if (result.ok) {
						
						if (result.data.pdf) {
							dateFormat = result.data.dateFormat.replace("{0:", "").replace("}", "");
							$('#page-template')
								.html($('#page-template')
									.html().replace("{title}", result.data.pdf.title + " (" + kendo.toString(new Date(), dateFormat) + ")"));
							result.data.pdf.template = $("#page-template").html();
						}
						if($("#kpoReportCustomStyle").length == 0 && result.data.CSSstyles){
							$("body").append(`<style id='kpoReportCustomStyle'>${result.data.CSSstyles}</style>`);
						}
						
						if(result.data.AfterRenderingScript) {
							
							window.location.reportSettingsGetted = true;
							if(!window.location.afterRenderingScript) {
								
								window.location.afterRenderingScript = new Function(result.data.AfterRenderingScript);
							}
						}
						reportsApp.generateReport(result.data)
					}
					else {
						console.log(result.errMsg);
						reportsApp.hideLoading(document.body);
					}
				},
				error: (result) => {
					console.log(result);
					reportsApp.hideLoading(document.body);
				}
			});
		},
		generateReport: (data) => {			
			
			dateFormat = data.dateFormat.replace("{0:", "").replace("}", "");
			var dataBoundFunction = function(){};
			var templateApplied = false
			var group = [];
			//rerender column template if it is a function
			//for (var i = 0; i < data.columns.length; i++) {
			var index = 0;
			var columnsConfigAppScope = angular.element($("#columnsConfigApp")).scope();
			var columnsData = columnsConfigAppScope.columnsData;
			data.columns.forEach(column => {
				
				if(column.groupable) {
					
					group.push(data.columns[index]);
				}
				
				if (reportsApp.currentConfig.columns) {
					
					column.width = reportsApp.currentConfig.columns[index].width;
					column.hidden = reportsApp.currentConfig.columns[index].hidden;
				}
				if (columnsData[index].isHidden) {
					
					column.hidden = true;
				}
				if (column.template) {
					
					templateApplied = true
					if (column.template.indexOf("return") > -1 && column.template.indexOf("dataBound:") > -1) {
						
						dataBoundFunction = new Function('e', column.template.replace("dataBound:", ""));
						delete column['template'];
					} else {
						
						if (column.template.indexOf("return") > -1) {
							
							column.template = new Function('e', column.template);
						}
					}
				}
				if (column.columns) {
					
					for (var j = 0; j < column.columns.length; j++) {
						
						if (column.columns[j].template) {
							
							if (column.columns[j].template.indexOf("return") > -1 && column.columns[j].template.indexOf("dataBound:") > -1) {
								
								dataBoundFunction = new Function('e', column.columns[j].template.replace("dataBound:", ""));
								delete data.columns[i].columns[j]['template'];
							} else {
								
								if (column.columns[j].template.indexOf("return") > -1) {
									
									column.columns[j].template = new Function('e', column.columns[j].template);
								}
							}
						}
					}
				}
				index++;
			})
			
			//rerender row template if it is a function
			if (data.rowTemplate && data.rowTemplate.indexOf("return") > -1) {
				
				templateApplied = true
				data.rowTemplate = new Function('e', data.rowTemplate);
			}
			
			$("#reportData").kendoGrid({
				toolbar: data.toolbar,
				excel: data.excel,
				pdf: data.pdf,
				dataSource: {
					data: data.dataSource,
					schema: data.schema,
					pageSize: data.pageSize,
					group:group,
					aggregate: data.aggregate
				},
				sortable: true,
				pageable: true,
				groupable: true,
				filterable: true,
				columnMenu: true,
				reorderable: true,
				resizable: true,
				columns: data.columns,
				
				rowTemplate: data.rowTemplate,
				excelExport: (e) => reportsApp.excelExport(e, templateApplied),
				dataBound: (e) => {
					dataBoundFunction(e);
					var grid = $("#reportData").data("kendoGrid");
					/*for (var i = 0; i < grid.columns.length; i++) {
						grid.autoFitColumn(i);
					}*/
					w = Math.round($('#reportData').width()/72*10)/10;
					h = Math.round(w/11*8.5*10)/10;
					grid.options.pdf.paperSize = [w+"in", h+"in"];
					
					bound = true;
				}
			});
			
			if (group.length > 0) {
				var grid = $("#reportData").data("kendoGrid"); 
				grid.hideColumn();
			}
			reportsApp.hideLoading(document.body);
			
			$("#reportData").data("kendoGrid").bind("pdfExport", function (e) {
				
				e.preventDefault();
				if (this.dataSource._group.length > 0) {
					kendo.alert("Unable to export to pdf. Remove column grouping.");
				} else {
					
					//e.preventDefault();
					reportsApp.showLoading(document.body);
					
					var oldPageSize = $("#reportData").data("kendoGrid").dataSource.pageSize();
					$("#reportData").data("kendoGrid").dataSource.pageSize($("#reportData").data("kendoGrid").dataSource.data().length);
					
					var hebrewChars = /[\u0590-\u05FF]+/
					var w = 0, h = 0; cols = 0;
					var widths = [];
					var headRow = [];
					var body = [];
					var alignment = 'left';
					var title = $("#reportData").data("kendoGrid").options.pdf.title + " (" + kendo.toString(new Date(), dateFormat) + ")";
					
					if (language == 'iw_IL') {
						
						alignment = 'right';
						title = "(" + kendo.toString(new Date(), dateFormat) + ") " + $("#reportData").data("kendoGrid").options.pdf.title;
					}
					
					$('th.k-header').each(function() {
						
						widths.push($(this).width());
						w += $(this).width();
						cols += 1;
						var value = $(this).find('.k-link').html();
						if (value.indexOf('<span') > -1) {
							
							value = value.split('<span')[0];
						}
						if (hebrewChars.test(value)) {
							
							value = value.split(" ").reverse().join("  ");
						}
						headRow.push({text: value, style: 'tableHeader', alignment: alignment, fillColor: 'gainsboro'});
					});
					
					if (language == "iw_IL") {
						
						widths.reverse();
						headRow.reverse();
					}
					
					w += cols * 9 + 80;
					h = Math.round((w) / 11 * 8.5);
					
					body.push(headRow);
					
					$('#reportData tbody tr').each(function() {
						var tableRow = [];
						$(this).find('td').each(function(i) {
							
							var value = $(this).html();
							var colspan = $(this).prop('colspan');
							
							if (value == '&nbsp;') value = ' ';
							if (value.indexOf('<p') > -1 && colspan > 1) {
								value = $(value).html().split('</a>')[1];
							}
							
							if (value.indexOf('<a') > -1) {
								value = $(value).html();
							}
							
							if (value != ' ' && hebrewChars.test(value)) {
								//value = value.split(" ").reverse().join("  ");
								symbolsCount = Math.round(((widths[i]) / 72) / (15/72) * ($('#reportData').width()/72/11)); // divider is font size ratio
								value = reportsApp.normalizeHebrewString(value, symbolsCount);
							}
							
							var color = '';
							
							if (reportsApp.rgbaToHex(window.getComputedStyle($(this).get(0)).backgroundColor) != '#000000') {
								color = reportsApp.rgbaToHex(window.getComputedStyle($(this).get(0)).backgroundColor);
							} else {
								color = '#ffffff'
							}
							if (value.indexOf('img') > -1) {
								var imgToExport = $(this).find('img').get(0);
								var canvas = document.createElement('canvas');
								canvas.width = imgToExport.width;
								canvas.height = imgToExport.height;
								canvas.getContext('2d').drawImage(imgToExport, 0, 0);
								tableRow.push({image: canvas.toDataURL('image/png'), fillColor: color, alignment: alignment});
							} else {
								tableRow.push({text: value, colSpan: colspan, fillColor: color, alignment: alignment});
							}
						});
						if (language == "iw_IL") {
							tableRow.reverse();
						}
						body.push(tableRow);
					});
					
					pdfMake.fonts = {
						Arial: {
							normal: 'ARIAL.TTF',
							bold: 'ARIALBD.TTF',
							italics: 'ARIALI.TTF',
							bolditalics: 'ARIALBI.TTF'
						}
					};
					
					var docDefinition = {
						pageSize: {width: w, height: h},
						pageOrientation: 'landscape',
						pageMargins: [ 40, 80, 40, 60 ],
						header:[{
							image: logoImg64,
							width: [$('#hiddenImgLogo').prop('naturalWidth')*$("#hiddenImgLogo").height()/$('#hiddenImgLogo').prop('naturalHeight')],
							height: 70,
							margin: [Math.round((w-($('#hiddenImgLogo').prop('naturalWidth')*$("#hiddenImgLogo").height()/$('#hiddenImgLogo').prop('naturalHeight'))-80)/2), 10],
						}],
						content: [
							{text: title, style: 'header', alignment: alignment},
							{	style: 'table',
								table: {
									headerRows: 1,
									dontBreakRows: true,
									widths: widths,
									body: body
								}
							},
						],
						pageBreakBefore: function (currentNode) {
							return currentNode.id === 'mediaRow' && currentNode.pageNumbers.length > 1;
						},
						footer: function(currentPage, pageCount) {
							var pages = `${lPage} ${currentPage} ${lOf} ${pageCount}`;
							if (language == "iw_IL") {
								pages = `${pageCount} ${lOf} ${currentPage} ${lPage}`;
							}
							return {
								margin:10,
								columns: [{
									fontSize: 17,
									text:[{
										text: '--------------------------------------------------------------------------' +
										'\n',
										margin: [0, 20]
									}, {
										text: pages,
									}],
									alignment: 'center'
								}]
							};
						},
						styles: {
							header: {
								fontSize: 20,
								bold: true,
								margin: [0, 0, 0, 10]
							},
							table: {
								margin: [0, 5, 0, 15],
								fontSize: 15
							},
							tableHeader: {
								bold: true,
								fontSize: 17,
								color: 'black'
							}
						},
						defaultStyle: {
							// alignment: 'justify'
							font: 'Arial'
						}
					}
					
					pdfMake.createPdf(docDefinition).download($("#reportData").data("kendoGrid").options.pdf.fileName);
					
					//return Page Size
					$("#reportData").data("kendoGrid").dataSource.pageSize(oldPageSize);
					reportsApp.hideLoading(document.body);
				}
			});
		},
		waitRendering: () => {
			reportsApp.showLoading(document.body);
			var oldPageSize = $("#reportData").data("kendoGrid").dataSource.pageSize();
			$("#reportData").data("kendoGrid").dataSource.pageSize($("#reportData").data("kendoGrid").dataSource.data().length);
			
			$(".k-grid-toolbar").hide();
			$(".k-grouping-header").hide();
			$(".k-grid-pager").hide();
			$(".k-i-more-vertical").hide();
			
			var colNum = $('th').length;
			$('#reportData tr').each(function(i){
				var el = $(this).get(0);
				html2canvas($(this).css('letterSpacing', '0.1px').get(0)).then(function (canvas) {
					$(el).html('<td colspan="' + colNum + '" style="padding:0;border:none;line-height:0;"><img id="i' + (i + 1) + '" src="' + canvas.toDataURL('image\png') + ' " /></td>');
				});
				exportFlag = (i + 1) ==  $('#reportData tr').length;
			});
			
			var w = Math.round($('#reportData').width()/72*10)/10;
			var h = Math.round(w/11*8.5*10)/10;
			
			var timerID = setInterval(function () {
				if ($('#i' + $('#reportData tr').length).length > 0) {
					clearInterval(timerID);
					kendo.drawing.drawDOM("#reportData", {
						forcePageBreak: ".page-break",
						paperSize: [w+"in", h+"in"],
						landscape: true,
						margin: {
							top: h/20 + "in",
							bottom: h/30 + "in",
							left: w/50 + "in",
							right: w/50 + "in"
						},
						//template: $("#reportData").data("kendoGrid").options.pdf.template,
						avoidLinks: true
					})
					.then(function(group){
						//restore elements
						$(".k-grid-toolbar").show();
						$(".k-grouping-header").show();
						$(".k-grid-pager").show();
						$(".k-i-more-vertical").show();
						
						//return Page Size
						$("#reportData").data("kendoGrid").dataSource.pageSize(oldPageSize);
						reportsApp.hideLoading(document.body);
						kendo.drawing.pdf.saveAs(group, $("#reportData").data("kendoGrid").options.pdf.fileName);
					});
				}
			}, 100);
		},
		
		normalizeHebrewString: (s, symbolsCount) => {
			var arr = s.split(" ");
			var strs = [];
			var str = ""
			if (arr.length > 0) {
				
				str = arr[arr.length-1];
				if (arr.length > 1) {
					for (var i = arr.length-2; i >= 0; i--) {
						
						if ((str + "  " + arr[i]).length > symbolsCount) {
							strs.push(str);
							str = arr[i];
						} else {
							str = str + "  " + arr[i];
						}
					}
				}
				strs.push(str);
			}
			
			return strs.reverse().join("\n");
		},
		
		getBase64Image: (img) => {
			// Create an empty canvas element
			var canvas = document.createElement("canvas");
			canvas.width = img.width;
			canvas.height = img.height;
			
			// Copy the image contents to the canvas
			var ctx = canvas.getContext("2d");
			ctx.drawImage(img, 0, 0);
			
			// Get the data-URL formatted image
			// Firefox supports PNG and JPEG. You could check img.src to
			// guess the original format, but be aware the using "image/jpg"
			// will re-encode the image.
			var dataURL = canvas.toDataURL("image/png");
			
			return dataURL.replace(/^data:image\/(png|jpg);base64,/, "");
		},
		
		rgbaToHex: (rgba) => {
			var parts = rgba.substring(rgba.indexOf("(")).replace(")", "").replace("(", "").split(",");
			if (parts.length > 1) {
				var r = parseInt(reportsApp.trim(parts[0]), 10);
				var g = parseInt(reportsApp.trim(parts[1]), 10);
				var b = parseInt(reportsApp.trim(parts[2]), 10);
				return ('#' + (r.toString(16).length == 1 ? (r.toString(16) + r.toString(16)) : r.toString(16)) + (g.toString(16).length == 1 ? (g.toString(16) + g.toString(16)) : g.toString(16)) + (b.toString(16).length == 1 ? (b.toString(16) + b.toString(16)) : b.toString(16)));
			} else {
				return "#000000";
			}
		},
		
		trim: (str) => {
			return str.replace(/^\s+|\s+$/gm,'');
		},
		
		showLoading: (target) => {
			
			var element = $(target);
			kendo.ui.progress(element, true);
		},
		
		hideLoading: (target) => {
			var element = $(target);
			kendo.ui.progress(element, false);
		},
		
		excelExport: (e, templateApplied) => {
			
			reportsApp.showLoading(document.body);
			console.log('Start Excel:' + Date());
			e.preventDefault();
			var workbook = e.workbook;
			var sheet = workbook.sheets[0];
			
			if (language == "iw_IL") {
				
				console.log('---Start RTL:' + Date());
				workbook.rtl = true;
				for (var i = 0; i < sheet.rows.length; i++) {
					
					for (var ci = 0; ci < sheet.rows[i].cells.length; ci++) {
						
						sheet.rows[i].cells[ci].hAlign = "right";
					}
				}
				console.log('---End RTL:' + Date());
			}
			
			bound = false;
			console.log('---Start HTML:' + Date());
			if (templateApplied) {
				
				oldPageSize = $("#reportData").data("kendoGrid").dataSource.pageSize();
				$("#reportData")
				.data("kendoGrid")
				.dataSource
				.pageSize($("#reportData").data("kendoGrid").dataSource.data().length);
			} else {
				bound = true
				console.log('------HTML Skipped:' + Date());
			}
			
			var timer = setInterval(() => {
				if (bound) {
					console.log('---End HTML:' + Date());
					var hrc = 0;
					
					console.log('---Start Internal Excel Operations:' + Date());
					for (var i = 0; i < sheet.rows.length; i++) {
						if (sheet.rows[i].type == 'header') hrc++
					}
					
					if (templateApplied) {
						
						let rowIndex = 0;
						sheet.rows.forEach((row) => {
							
							if (row.type == 'data') {
								
								let cellIndex = 0;
								row.cells.forEach((cell) => {
									
									if (reportsApp.rgbaToHex(
										window.getComputedStyle(
										$(	$("#reportData")
											.data("kendoGrid")
											.tbody.find("tr")[rowIndex-hrc]
										)
										.find("td")[cellIndex]).backgroundColor) != "#000000") {
											
										cell.background =
											reportsApp.rgbaToHex(
												window
												.getComputedStyle(
												$($("#reportData")
													.data("kendoGrid")
													.tbody
													.find("tr")[rowIndex-hrc])
												.find("td")[cellIndex])
												.backgroundColor);
									}
									cell.color =
										reportsApp.rgbaToHex(
											window
											.getComputedStyle(
											$($("#reportData")
												.data("kendoGrid")
												.tbody
												.find("tr")[rowIndex-hrc])
											.find("td")[cellIndex]).color);
									if (cell.value === true) {
										
										cell.value = 'Yes';
									}
									if (cell.value === false) {
										
										cell.value = 'No';
									}
									cellIndex++;
								})
							}
							rowIndex++;
						})
					} else {
						
						console.log('------Internal Excel Operations Skipped:' + Date());
					}
					
					console.log('---End Internal Excel Operations:' + Date());
					
					if (templateApplied) {
						
						$("#reportData").data("kendoGrid").dataSource.pageSize(oldPageSize);
					}
					
					console.log('---Start Saving:' + Date());
					kendo.saveAs({
						dataURI: new kendo.ooxml.Workbook(workbook).toDataURL(),
						fileName: $("#reportData").data("kendoGrid").options.excel.fileName
					});
					console.log('---End Saving:' + Date());
					
					clearInterval(timer);
					console.log('End Excel:' + Date());
					reportsApp.hideLoading(document.body);
				}
			}, 10);
		}
	};
	$.extend(reportsApp, body);
	reportsApp.init();
})();

