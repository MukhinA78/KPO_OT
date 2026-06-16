var reportsApp = (reportsApp)?reportsApp:{};
(function () {
	var body = {
		init: () => {
			$(document).ready(() => {
				reportsApp.restController.getImgFile()
				.then((result) => {
					
					logoImg64 = result.fLogoFile;
				})
				.caught((err) => {console.log(err.message)})
				
				reportsApp.dataSources.reportsListDataSource.fetch();
				
				$("#reportsList").kendoComboBox({
					autoWidth: true,
					dataSource: reportsApp.dataSources.reportsListDataSource,
					dataTextField: "Title",
					dataValueField: "Id",
					select: (e) => {
						if ($("#reportData").data("kendoGrid")) {
							$("#reportData").data("kendoGrid").destroy();
							$("#reportData").html("");
						}
						reportsApp.addReportIdToConfig(e.dataItem.Id);
						reportsApp.renderParameters(e.dataItem.Id);
					}
				});
				
				$($("#reportsList").data("kendoComboBox").input).prop("disabled", true);
				
				reportsApp.dataSources.savedConfigsDataSource.fetch();
				
				$("#savedConfigsList").kendoComboBox({
					autoWidth: true,
					dataSource: reportsApp.dataSources.savedConfigsDataSource,
					dataTextField: "ConfigName",
					dataValueField: "Id",
					select: (e) => {
						if (typeof e.dataItem.Config == "string") {
							
							e.dataItem.Config = JSON.parse(e.dataItem.Config);
						}
						reportsApp.loadConfig(e.dataItem);
					}
				});
				
				$($("#savedConfigsList").data("kendoComboBox").input).prop("disabled", true);
				
				$("#columnCount").kendoComboBox({
					autoWidth: true,
					dataSource: reportsApp.dataSources.columnsCountDataSource,
					dataTextField: "text",
					dataValueField: "id",
					width: 20,
					select: (e) => {
						$(".data-template").css("column-count", e.dataItem.id);
						reportsApp.addColumnCountToConfig(e.dataItem.id);
					}
				});
				
				$($("#columnCount").data("kendoComboBox").input).prop("disabled", true)
				
				$("#runReport").kendoButton();
				$("#saveReportConfig").kendoButton();
				$("#deleteReportConfig").kendoButton();
				kendo.culture(jsLanguage);
				
				reportsApp.reportDialog.saveFunc = '';
				reportsApp.reportDialog.saveParams = [];
			});
			
			$(window).on("load", () => {
				
				setTimeout(() => {
					
					const queryString = window.location.search;
					const urlParams = new URLSearchParams(queryString);
					reportsApp.defaultTemplateID = urlParams.get('defaultTemplateID');
					reportsApp.autoRun = urlParams.get('autoRun');
					
					window.location.autoAfterRenderInterval = window.setInterval(() => {
						
						if (window.location.reportSettingsGetted) {
							
							window.location.reportSettingsGetted = null;
							if (window.location.afterRenderingScript){
								window.location.afterRenderingScript();
							}
						}
					}, 10);
					
					$(document).keyup((event) => {
						if ($(".k-textbox, .field").is(":focus") && event.key == "Enter") {
							// Do work
							$("#runReport").click();
						}
					});
					
					if (reportsApp.defaultTemplateID) {
						
						var cb = $("#reportsList").data("kendoComboBox");
						cb.value(reportsApp.defaultTemplateID);
						reportsApp.renderParameters(reportsApp.defaultTemplateID);
						reportsApp.doAutoRun();
					}
				});
			});
			
			reportsApp.saveAsDialog = $("#dialogSaveConfigAs").kendoDialog({
				width: '450px',
				title: 'Save Current State',
				closable: true,
				modal: true,
				visible: false,
				content: kendo.template($('#template-save-as-dialog').html()),
				actions: [
					{text: 'Cancel' },
					{text: 'Save', primary: true, action: (e) => {
						
						reportsApp.saveReportConfigData();
						return false;
					}}
				],
				initOpen: () => {
				}
			});
			
			reportsApp.columnsConfigDialog = $("#columnsConfigDialogAs").kendoDialog({
				width: '800px',
				height: '600px',
				title: 'Columns config',
				closable: true,
				modal: true,
				visible: false,
				content: kendo.template($('#template-columns-config-dialog').html()),
				actions: [
					{text: 'Apply and Close'}
				],
				initOpen: () => {
				}
			});
			
			reportsApp.deleteCurrentConfigDialog = $("#dialogDeleteCurrentConfig").kendoDialog({
				width: '450px',
				title: 'Delete current state',
				closable: true,
				modal: true,
				visible: false,
				//content: kendo.template($('#template-save-as-dialog').html()),
				actions: [
					{text: 'Cancel' },
					{text: 'Delete', primary: true, action: (e) => {
						
						reportsApp.deleteCurrentConfigData();
						return false;
					}}
				],
				initOpen: () => {
				}
			});
			
			reportsApp.reportDialog = $("#dialogReport").kendoDialog({
				width: '450px',
				title: 'Undefined',
				closable: true,
				modal: true,
				visible: false,
				content: ()=>{return "Please wait..."},
				actions: [
					{text: 'Cancel' },
					{text: 'Save', primary: true, action: (e) => {
						let paramsNames = reportsApp.reportDialog.saveParams;
						let params = {};
						for(let i=0; i < paramsNames.length; i++) {
							let val = $(`#${paramsNames[i]}`).val();
							params[`${paramsNames[i]}`] = val;
						}
						let paramsStr = JSON.stringify(params);
						reportsApp.restController.saveReportDialogData(reportsApp.reportDialog.saveFunc, paramsStr)
						.then((res)=>{
							if(res.ok) {
									reportsApp.showMessage('OK', 'The data have been saved.');
									$("#runReport").click();
							} else {
								throw new Error(res.errMsg);
							}
						})
						.caught((err) => {
							console.log(err);
							reportsApp.showError("The data could not be saved.");
						});
						// return false;
					}}
				],
				animation: {
   					close: {
      					effects: "fade:out"
    				}
  				},
				initOpen: () => {
				}
			});
		}
	};
	$.extend(reportsApp, body);
})();