var layout = 0;

$(document).ready(function() {
		
	$("#top_recs").kendoComboBox({
	dataTextField: "text",
	dataValueField: "value",
	dataSource: [
	{ text: "1", value: "1" },
	{ text: "5", value: "5" },
	{ text: "10", value: "10" },
	{ text: "15", value: "15" },
	{ text: "20", value: "20" },
	{ text: "25", value: "25" }
	],
	//filter: "contains",
	//suggest: true,
	//index: -1,
	value: '1'
	});	
	
	
	$("#intpopup_" + gv.yearAttr.ID).kendoComboBox({
		dataSource: gv.yearAttr.ValidValues
	});

	$("#text_" + gv.docTypeAttr.ID).kendoComboBox({
		dataSource: gv.docTypeAttr.ValidValues
	});
	
	$('#run').kendoButton({
		click: run
	});

	$('#exportToPDF').kendoButton({
		click: function (e){
			var chart = $("#data").getKendoChart();
			if (chart != null){
				chart.saveAsPDF();
			}
		}
	});
	
	$('#exportToImage').kendoButton({
		click: function (e){
			var chart = $("#data").getKendoChart();
			if (chart != null){
				chart.exportImage().done(function(data) {
		kendo.saveAs({
		dataURI: data,
		fileName: "chart.png"
		});
		});	
			}
		}
	});	
	
	$(document).keypress(function(event){
		
		var keycode = (event.keyCode ? event.keyCode : event.which);
		if(keycode == '13'){
			run();
		}
		
	});
});

function shortLabels(value) {
	if (value.length > 20) {
		value = value.substring(0, 20);
	}
	return value;
}

function labelTemplate(e) {
	var s1 = "";
	var words = e.value.split(" ");
	var curStr = words[0];
	
	for (var i = 1; i < words.length; i++) {
			if ((curStr + words[i]).length <= 25)
			{
				curStr += " " + words[i];
			} else {
				s1 += curStr + "\n";
				curStr = words[i];
			}
	}
	
	s1 += curStr;
	return s1;
}

function run() {
	
	var year = $("#intpopup_" + gv.yearAttr.ID).data("kendoComboBox").value();
	var docType = $("#text_" + gv.docTypeAttr.ID).data("kendoComboBox").value();
	var topRecs = $("#top_recs").data("kendoComboBox").value();
	
	if (year == "" || docType == ""){
		var errorMessage = $("#errorMessage");
		errorMessage.kendoDialog( {
			width: "400px",
			title: "Error!",
			closable: true,
			modal: true,
			content: "<p>Please, specify all parameters.<p>"
		});
		errorMessage.data("kendoDialog").open();
		return;
	}
	
	$('#data').empty();
	$('#data').removeClass();
	kendo.ui.progress($('#data'), true);
	
	$.ajax({
		url: gv.urlPrefix + '?func=kpointegrations.getCorStackholderReportData',
		dataType: 'json',
		data: {
			categoryID: gv.categoryID,
			year: year,
			docType: docType,
			topRecs: topRecs
		},
		success: function(result) {
			if (result.ok){
				kendo.ui.progress($('#data'), false);
				
				if (result.data.length == 0) {
					$('#data').html('<div class="no-records">' + 
							'<h2>No data found for your query.</h2>' + 
					'</div>')
				} else {
					var title = "Statistical data of " + (docType == "IN" ? "incoming" : "outgoing") + " letters (20" + year + ")";
					$("#data").kendoChart( {
						title: {
						text: title,
								color: "BFA000",
								font: "24px sans-serif"	
						},
						series: [{
							type: "column",
							data: result.data,
							field: "cnt",
							categoryField: "SkackholderName",
						}],
						seriesDefaults: {
							type: "column",
							labels: {
								visible: true,
								background: "transparent"
							}
						},
						categoryAxis: {
							field: "SkackholderName",
							title:{
								text: "Main counterparts sending letters",
								background: "transparent",
								color: "BFA000",
								font: "20px sans-serif"
							},
							labels: {
								template: labelTemplate
							}
						},
						valueAxis:{
							title:{
								text: "Quantity",
							background: "transparent",
							color: "BFA000",
							font: "20px sans-serif"
							}
							//,majorUnit: 1
						}
					});
				}
			}
			else {
				kendo.ui.progress($('#data'), false); 
				
				var errorMessage = $("#errorMessage");
				errorMessage.kendoDialog({
					width: "400px",
					title: "Error message from Content Server",
					closable: true,
					modal: true,
					content: "<p>"+result.errMsg+"<p>"
				});
				errorMessage.data("kendoDialog").open();
			}
		},
		error: function(result) {
			kendo.ui.progress($('#data'), false);
			var errorMessage = $("#errorMessage");
			errorMessage.kendoDialog({
				width: "400px",
				title: result.statusText,
				closable: true,
				modal: true,
				content: result.responseText
			});
			errorMessage.data("kendoDialog").open();
		}
	});
}