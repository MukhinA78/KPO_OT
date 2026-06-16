var app = angular.module('exclusionApp', ['ngAnimate']);
app.controller('exclusionController', function($scope, $timeout ) {
	$scope.dataRecords = dataRecords;
	$scope.today = new Date();
	$scope.convertToDate = function (theDate){
		return new Date(theDate);
	};
	$scope.orderByField = 'ToDate';
	$scope.reverseSort = false;
	$scope.excludeUser = function(rec){
		if	(confirm("Are you sure?")){
			$scope.ExcludeUser(rec);
		}
	};
	$scope.ExcludeUser = function(rec) {
		 
		jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				'func'	:	"pawdpermtemplates.ExcusionUsersExclude",
				'gID'	:	rec.ID,
				'uID'	:	rec.ChildID
			},
			success: function(response, status, xhr){ 
				var ct = xhr.getResponseHeader("content-type") || "";
				if (ct.indexOf('html') > -1) {
				  alert("Error dispatching request. You maybe need to log in...");
				}
				if (ct.indexOf('json') > -1) {
					if(response.ok){
						jQ("#notification-excluded").empty().append("Excluded: " + rec.UDisplayName + " from " + rec.GName).fadeIn("slow").delay(5000).fadeOut(500);
						$scope.dataRecords.splice($scope.dataRecords.indexOf(rec), 1);
						setTimeout(function(){ $scope.$apply(); });
					} else {
						//alert( response.errMsg);
						jQ("#errorMsg").empty().append(response.errMsg)
						jQ("#notification-error").fadeIn("slow");
						jQ("#dismiss").click(function(){
						   jQ("#notification-error").fadeOut("slow");
						});
					}
				}
			},
			error: function (jqXHR, exception) {
				var msg = '';
				if (jqXHR.status === 0) {
					msg = 'Not connect.\n Verify Network.';
				} else if (jqXHR.status == 404) {
					msg = 'Requested page not found. [404]';
				} else if (jqXHR.status == 500) {
					msg = 'Internal Server Error [500].';
				} else if (exception === 'parsererror') {
					msg = 'Requested JSON parse failed.';
				} else if (exception === 'timeout') {
					msg = 'Time out error.';
				} else if (exception === 'abort') {
					msg = 'Ajax request aborted.';
				} else {
					msg = 'Uncaught Error.\n' + jqXHR.responseText;
				}
				alert(msg);
			}
		}
	)};
	
	$scope.editDate = function(rec){
		rec.showDatePicker = true;
		
		var datepicker = jQ( "#datepicker_" + rec.ID + "_" + rec.ChildID ).datepicker({
			  changeMonth: true,
			  changeYear: true
			});
		datepicker.datepicker( "option", "dateFormat", "dd.mm.yy" );
		datepicker.datepicker( "setDate", new Date(rec.ToDate));
		
	};
	
	$scope.setNewDate = function(rec){
		var datepicker = jQ( "#datepicker_" + rec.ID + "_" + rec.ChildID )
		rec.ToDate = datepicker.datepicker( "getDate" ).toJSON();
		
		jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				'func'	:	"pawdpermtemplates.SetNewDate",
				'gID'	:	rec.ID,
				'uID'	:	rec.ChildID,
				'newDate':	rec.ToDate
			},
			success: function(response, status, xhr){ 
				var ct = xhr.getResponseHeader("content-type") || "";
				if (ct.indexOf('html') > -1) {
					alert("Error dispatching request. You maybe need to log in...");
				}
				if (ct.indexOf('json') > -1) {
					if(response.ok){
						//alert( response.value );
						rec.showDatePicker = false;
						
						jQ("#notification-saved").fadeIn("slow").delay(1000).fadeOut(500);
						
						setTimeout(function(){ $scope.$apply(); });
					} else {
						//alert( response.errMsg);
						jQ("#errorMsg").empty().append(response.errMsg)
						jQ("#notification-error").fadeIn("slow");
						jQ("#dismiss").click(function(){
							jQ("#notification-error").fadeOut("slow");
						});
					}
				}
			},
			error: function (jqXHR, exception) {
				var msg = '';
				if (jqXHR.status === 0) {
					msg = 'Not connect.\n Verify Network.';
				} else if (jqXHR.status == 404) {
					msg = 'Requested page not found. [404]';
				} else if (jqXHR.status == 500) {
					msg = 'Internal Server Error [500].';
				} else if (exception === 'parsererror') {
					msg = 'Requested JSON parse failed.';
				} else if (exception === 'timeout') {
					msg = 'Time out error.';
				} else if (exception === 'abort') {
					msg = 'Ajax request aborted.';
				} else {
					msg = 'Uncaught Error.\n' + jqXHR.responseText;
				}
				alert(msg);
			}
		}
	)};
	
})