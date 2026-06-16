var app = angular.module( 'logApp', ['MavAngularDirectives'] );
app.directive('maincontent', function ($window) {
	return function ( scope, element ) {
		var w = angular.element($window);
		scope.getWindowDimensions = function () {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		scope.$watch(scope.getWindowDimensions, function( newValue, oldValue ) {
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			scope.style = function () {
				return {
					//'width': (newValue.w - 25),
					'height': (newValue.h - 320)
				};
			};
		}, true );
		
		w.bind('resize', function () {
			scope.$apply();
		} );
		
		w.bind("load", function(e){
			scope.$apply();
		});
	}
});

app.controller( 'logCtrl', function( $scope, $timeout ) {
	$scope.logRecords = dataRecords
	$scope.countRecords = 0;
	$scope.countRecords = countRecords;
	$scope.currentPage = currentPage;
	$scope.pageCount = pageCount;
	$scope.messageFilter = "";
	$scope.typeFilter = "";
	$scope.dateFrom = "";
	$scope.dateTo = "";
	$scope.pageOfStr = $scope.currentPage + "/" + $scope.pageCount;
	$scope.modalScope = null;
	$scope.clearFiltered = function() {
		$scope.currentPage = 1;
		$scope.messageFilter = "";
		$scope.typeFilter = "";
		$scope.dateFrom = "";
		$scope.dateTo = "";
		$scope.getPageData();
	};
	
	$scope.getFilteredDocData = function() {
		$scope.getPageData();
	};
	
	$scope.getPageData = function() {
		var go = false;
		if( $scope.dateFrom && $scope.dateTo ) {
			if( moment($scope.dateFrom, 'YYYY-MM-DD h:mm:ss').toDate().getTime() > moment($scope.dateTo, 'YYYY-MM-DD h:mm:ss').toDate().getTime() ) {
				$scope.modalScope.alert( "Error", tr.incorrectFilterInterval, "error");	
			} else {
				go = true
			}
		} else {
			if( !$scope.dateFrom && !$scope.dateTo ){
				go = true
			}
			if( $scope.dateFrom && !$scope.dateTo ){
				alert( tr.incorrectFilterInterval );
			}
			if( !$scope.dateFrom && $scope.dateTo ){
				alert( tr.incorrectFilterInterval );
			}
		}
		if( go ) {
			$scope.isError = false;
			$scope.modalScope.loading( "Waiting...");
			return Promise.resolve( $.ajax({
				type: "POST",
				url: urlPrefix,
				data: {
					'func'				:	"pmeattachmentsadmin.pmedocUpdateRigthsLogPageData",
					'currentPage'		:	$scope.currentPage,
					'typeFilter'		:	$scope.typeFilter,
					'messageFilter'		:	$scope.messageFilter,
					'dateTo'			:	$scope.dateTo,
					'dateFrom'			:	$scope.dateFrom
				}
			}) )
			.then( function( res ){
				$scope.currentPage = res.currentPage;
				$scope.pageCount = res.pageCount;
				$scope.pageOfStr = $scope.currentPage + "/" + $scope.pageCount;
				$scope.logRecords = res.logDatArray;
				$scope.countRecords = res.countRecords;
				setTimeout(function(){ $scope.$apply(); });
			} )
			.caught( function( err ) {
				$scope.isError = true;
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				if( !$scope.isError ) {
					$scope.modalScope.close()
				}
			})
		}
	};
	
	$scope.prevPage = function(){
		if( $scope.currentPage > 1 ){
			$scope.currentPage = $scope.currentPage - 1;
			$scope.getPageData();
		}
	};
	
	$scope.nextPage = function(){
		if( $scope.currentPage < $scope.pageCount ){
			$scope.currentPage = $scope.currentPage + 1;
			$scope.getPageData();
		}
	};
	
	$scope.firstPage = function(){
		if( $scope.currentPage != 1 ){
			$scope.currentPage = 1;
			$scope.getPageData();
		}
	};
	
	$scope.lastPage = function(){
		if( $scope.currentPage != $scope.pageCount ){
			$scope.currentPage = $scope.pageCount;
			$scope.getPageData();
		}
	};
	
	$scope.refresh = function(){
		$scope.getPageData();
	};
	
	$scope.deleteAll = function(){
		$scope.isError = false;	
		return $scope.modalScope.confirm( "Message", tr.AreYouShure, "quest")
		.then( function( res ) {
			if( res ) {
				return Promise.resolve( $.ajax({
					type: "POST",
					url: urlPrefix,
					data: {
						'func'	:	"pmeattachmentsadmin.pmedocUpdateRigthsDeleteLog"
					}
				} ) )
				.then( function( res ){
					return $scope.getPageData();
				} )
			}
		} )
		.caught( function( err ) {
			$scope.isError = true;
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
		.finally( function() {
			if( !$scope.isError ) {
				$scope.modalScope.close()
			}
		})
	};
	
	$scope.decodeURIComponent = function( val ) {
		return decodeURIComponent( val )
	};
	
	$( "#DateFromSelector" ).datetimepicker({ 
		dateFormat: 'yy-mm-dd',
		timeFormat: 'hh:mm',
		changeYear: true,
		changeMonth: true,
		showButtonPanel: true,
		monthNamesShort:tr.caledar.monthNamesShort,
		monthNames:tr.caledar.monthNames,
		dayNamesMin:tr.caledar.dayNamesMin,
		dayNamesShort:tr.caledar.dayNamesShort,
		dayNames: tr.caledar.dayNames,
		prevText: tr.caledar.prevText,
		nextText: tr.caledar.nextText,
		closeText: tr.caledar.closeText,
		currentText:tr.caledar.nowText, 
		timeText: tr.caledar.timeText, 
		hourText: tr.caledar.hourText,
		minuteText: tr.caledar.minuteText,
		onSelect: function(dateText, inst) {
			$scope.dateFrom = dateText;
		},
		onChangeMonthYear: function(dateText, inst) { 
			$scope.dateFrom = $( "#DateFromSelector" ).val();
		}
	});	
	
	$( "#DateToSelector" ).datetimepicker({ 
		dateFormat: 'yy-mm-dd', 
		timeFormat: 'hh:mm',
		changeYear: true,
		changeMonth: true,
		showButtonPanel: true,
		monthNamesShort:tr.caledar.monthNamesShort,
		monthNames:tr.caledar.monthNames,
		dayNamesMin:tr.caledar.dayNamesMin,
		dayNamesShort:tr.caledar.dayNamesShort,
		dayNames: tr.caledar.dayNames,
		prevText: tr.caledar.prevText,
		nextText: tr.caledar.nextText,
		closeText: tr.caledar.closeText,
		currentText:tr.caledar.nowText,
		timeText: tr.caledar.timeText,
		hourText: tr.caledar.hourText,
		minuteText: tr.caledar.minuteText,
		onSelect: function(dateText, inst) {
			$scope.dateTo = dateText;
		},
		onChangeMonthYear: function(dateText, inst) {
			$scope.dateTo = $( "#DateToSelector" ).val()
		}
	});	
} );