$(document).ready(function() {
	kendo.culture().calendar.firstDay = 1; //set Monday as first day of week
	
	$.each(gv.FilterAttrs, function(i,elem){
		if (elem.Type == 600) { //Dictionary
			var dataTextField
			elem.CurrentDictionaryData.columnData.forEach(function(element){
				if (element.IsShowInAttribute && (element.dataIndex == element.dataIndex_0)){
					dataTextField = element.dataIndex
				}
			});
			$("#dict_" + elem.filterName).kendoComboBox({
				dataTextField: dataTextField,
				dataValueField: 'Attr_RecordID',
				dataSource: elem.CurrentDictionaryData.DicrionaryGridData,
				filter: 'contains',
				suggest: true
			});
		} else if ([10058, 630, -7].indexOf(elem.Type) >= 0) { //Date, PAWD Date
			if (elem.datenorange) {
				var dtp = $("#datenorange_" + elem.filterName).kendoDatePicker({
					format: "dd/MM/yyyy",
					labels: false
				}).data("kendoDatePicker");
			} else {
				var dtp = $("#date_" + elem.filterName).kendoDateRangePicker({
					format: "dd/MM/yyyy",
					labels: false
				}).data("kendoDateRangePicker");
				var clearButton = '<span class="k-link k-link-clear" title="Clear date range" aria-label="Clear the DateTimePicker"><span unselectable="on" class="k-icon k-i-close" aria-controls="date_'+ elem.ID + '"></span></span>';
				//var clearButton = '<span>ClearХХ</span>';
				dtp.wrapper.find(".k-daterangepicker").prevObject.append(clearButton);
			}
		}
	});
	
	$(".k-link.k-link-clear").on("click", function(e) {
		var dtp = $(e.target).closest(".k-daterangepicker").data("kendoDateRangePicker");
		dtp.range({start: null, end: null});
		dtp.trigger("change");
	});
	
	$('#run').kendoButton({
		click: run
	});
	
	$(document).keypress(function(event){
		
		var keycode = (event.keyCode ? event.keyCode : event.which);
		if(keycode == '13'){
			run();	
		}
	});
	
});

function run() {
	var rData = {};
	var comboboxes = $("input[class='combobox_attr']").each(function (){
		var attrValue = $(this).data("kendoComboBox").value();
		if (typeof attrValue !== 'undefined' && attrValue != ''){
			rData[this.getAttribute("name")] = attrValue;
		}
	});
	//$.each(gv.FilterAttrs, function(i,elem){
	$("div[class*='date_attr']").each(function (){
		var daterangepicker = $(this).data("kendoDateRangePicker");
		var range = daterangepicker.range();
		if (typeof range !== 'undefined' && range !== null && range != ''){
			if (typeof range.start !== 'undefined' && range.start !== null && range.start != '' &&
				typeof range.end !== 'undefined' && range.end !== null && range.end != ''){
				rData[this.getAttribute("name")] = {
						start: formatDate(range.start),
						end: formatDate(range.end)
				};
			}
		}
	});
	
	$("input[class*='datenorange_attr']").each(function (){
		var kendoDatePicker = $(this).data("kendoDatePicker");
		var date = (kendoDatePicker)?kendoDatePicker.value():null;
		if (typeof date !== 'undefined' && date !== null && date != ''){
				
				rData[this.getAttribute("name")] = {
						date: formatDate(date)
				
			}
		}
	});
	
	$("input[class*='text_attr']").each(function (){
		var attrValue = $(this).val();
		if (typeof attrValue !== 'undefined' && attrValue != ''){
			rData[this.getAttribute("name")] = attrValue;
		}
	});
	
	$('#data').empty();
	$('#data').removeClass();
	kendo.ui.progress($('#data'), true);

	$.ajax({
		url: baseURL + '?func=kpointegrations.getJOCMultiReportData',
		dataType: 'json',
		data: {
			rData: JSON.stringify(rData),
			configID: gv.configID
		},
		success: function(result) {
			if (result.ok){
				kendo.ui.progress($('#data'), false);
				if (result.data.length == 0) {
					$('#data').html('<div class="no-records">' + 
							'<h2>No data found for your query.</h2>' + 
					'</div>')
				} else {
				
					$('#data').kendoGrid({
						toolbar: [	"excel",
									{template: 	'<input style="vertical-align:middle;" type="checkbox" id="excelExportAll" checked="true">' + 
												'<label for="excelExportAll" title="If unchecked, only the current page is exported">Export all pages</label>'}],
						excel: {
							allPages: true
						},
						excelExport: function(e) {
							e.preventDefault();
							var workbook = e.workbook;
							var sheet = workbook.sheets[0];
							var urlPrefix = window.location.protocol + "//" + window.location.host;
							
							for (var i = 1; i < sheet.rows.length; i++) {
								var row = sheet.rows[i];
								// we create a formula hyperlink for document link
								row.cells[0].formula = '=HYPERLINK("' + urlPrefix + row.cells[0].value + '","open")';
								// We set the color property as blue, underlined and right aligned to make it look like a link
								row.cells[0].format = '[Blue]';
								row.cells[0].underline = true;
								row.cells[0].textAlign = 'right';
								//replace html tags in all sheet with regExp
								for (var cellIndex = 0; cellIndex < row.cells.length; cellIndex ++) {
									var cell = row.cells[cellIndex];
									// replace <br> and <br/> to line break
									if(cell.value && cell.value.toString().indexOf("<br/>") >= 0){
										cell.value = cell.value.replace(/<br[\/]?>/g, "\n");   
										cell.wrap = true;
									}
									// remove all another tags
									if(typeof cell.value === 'string'){
										cell.value = cell.value.replace(/<[^>]*>/g, "");
									}
								}
							}
							
							kendo.saveAs({
								dataURI: new kendo.ooxml.Workbook(workbook).toDataURL(),
								fileName: ( ( gv.title ) ? gv.title : "JOC Consolidated Report" ) + " " + formatDate(new Date()) + ".xlsx"
							});
						},
						dataSource: {
							data: result.data,
							pageSize: 20
						},
						sortable: {
							mode: "single",
							allowUnsort: true
						},
						pageable: true,
						resizable: true,
						dataBound: function() {
							var columsSumWidth = 0
							for (var i = 0; i < this.columns.length - 1; i++) {
								this.autoFitColumn(i);
								columsSumWidth += this.thead.closest("table").children("colgroup").find("col").eq(i).width();
							}
							var tableWidth = this.tbody.closest("table").width();
							var minColumnWidth = 200;
							
							var lastThead = this.thead.closest("table").children("colgroup").find("col").eq(this.columns.length - 1);
							var lastTbody = this.tbody.closest("table").children("colgroup").find("col").eq(this.columns.length - 1); 
							if (tableWidth - columsSumWidth < minColumnWidth){
								lastThead.width(minColumnWidth);
								lastTbody.width(minColumnWidth);
							}
						},
						columns: result.header
					});
				};
				
				$("#excelExportAll").on("change", function(e) {
					$('#data').data("kendoGrid").options.excel.allPages = $(this).is(':checked');
				});
				
			}
			else {
				kendo.ui.progress($('#data'), false);
				console.error(result)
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
			console.log(result);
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

function formatDate(date) {
	if(date === null){
		return null;
	}
	
	var day = date.getDate();
	var month = date.getMonth() + 1;
	var year = date.getFullYear();
	if (day < 10) {
		day = "0" + day;
	}
	if (month < 10) {
		month = "0" + month;
	}
	return  year + month.toString() + day;
}