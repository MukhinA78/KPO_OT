$(document).ready(function(){
	$( "#viewfilterFromDate,#viewfilterToDate" ).datepicker({
		dateFormat: "dd.mm.yy"
	});
	
	// fixed TableA header	
	var $header = $("#TableA > thead").clone();
	var $fixedHeader = $("#TableAH").append($header);

	$(window).on("scroll resize", function() {
		var offset = $(this).scrollTop();
		var tableOffset = $("#TableA").offset().top;
		var TableAHwidth =  $("#TableA > thead").width();
		$("#TableAH").width(TableAHwidth);		
		if (offset >= tableOffset && $fixedHeader.is(":hidden")) {
			$fixedHeader.show();
		}
		else if (offset < tableOffset) {
			$fixedHeader.hide();
		}
	});	

	// fixed TableB header
	var $header2 = $("#TableB > thead").clone();
	var $fixedHeader2 = $("#TableBH").append($header2);

	$(window).on("scroll resize", function() {
		var offset2 = $(this).scrollTop();
		var tableOffset2 = $("#TableB").offset().top;
		var TableBHwidth = $("#TableB > thead").width();
		$("#TableBH").width(TableBHwidth);
		if (offset2 >= tableOffset2 && $fixedHeader2.is(":hidden")) {
			$fixedHeader2.show();
		}
		else if (offset2 < tableOffset2) {
			$fixedHeader2.hide();
		}
	});
	
	
	$( function() {
		var tabs=$( "#tabs" ).tabs({
		  active: $("#selTab").val(),
		  activate: function( event, ui ) {
		  	$("#selTab").val(tabs.tabs('option', 'active'));
		  	$(window).scroll();	// fixed table header, this fix bug with header
		  }
		});
	});
	$('.browseRow1').hover(function() {
	    $(this).addClass('slctrow');
	}, function() {
	    $(this).removeClass('slctrow');
	});
	$( "#dialog" ).dialog({
			autoOpen: false,
	      	resizable: false,
	      	height: "auto",
	      	width: 400,
	      	modal: true,
	      	buttons: {
		        "Confirm": function() {
					$("#pkgnumber").val();
					$("#queue_action").val();
					$("#myform").submit();
				},
		        "Cancel": function() {
		          $( this ).dialog( "close" );
    			}
  			}
  	});
  	$( function(){
		var rowcounterA = document.getElementById("TableA").rows.length;
		var rowcounterB = document.getElementById("TableB").rows.length;
		document.getElementById("rowcounterA").innerHTML = rowcounterA - 1;
		document.getElementById("rowcounterB").innerHTML = rowcounterB - 1; // rows counter - table header
	});
	
});	//docrdy end
	
function filterRowsByStatus(status){
	if(status=='ALL')
		$('#pq_tbody tr').show();
	else{
		$('#pq_tbody tr').hide();
		$('.STATUS_'+status).show();
	}
};	

function btnfltdate(){
	$("#sfromdate").val( $("#viewfilterFromDate").val());
	$("#stodate").val( $("#viewfilterToDate").val());
		$("#myform").submit();
};
	
function opndlg (p1, p2, p3){
	$("#dialog").dialog( "open" );
		$("#pkgnumber").val(p1);
		$("#queue_action").val(p2);
		$("#mydlg").text('Do you want '+ p2 + ' \u0022' + p3 + '\u0022 ?');
	return true
};	

