var app = angular.module('logApp', ['MavAngularDirectives']);
app.controller('logCtrl', function($scope, $timeout ) {
	$scope.logRecords = dataRecords;
	$scope.countRecords = 0;
	$scope.countRecords = countRecords;
	$scope.currentPage = currentPage;
	$scope.pageCount = pageCount;
	$scope.docNameFilter = "";
	$scope.dateTo = "";
	$scope.dateFrom = "";
	$scope.pageOfStr = $scope.currentPage + "/" + $scope.pageCount;
	
	$scope.clearFiltered = function() {
		$scope.currentPage = 1;
		$scope.docNameFilter = "";
		$scope.dateFrom = "";
		$scope.dateTo = "";
		$scope.getPageData();
	};
	
	$scope.deleteAll = function(){	
		$scope.modalScope.loading( "Waiting..." );
		$scope.isError = false;		
		return Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				'func'	:	"pawdnotificationsadmin.deleteAllSendLog"
			}
		}) )
		.then( function( res ){
			return $scope.getPageData();
		} )
		.caught( function( err ) {
			$scope.isError = true;
			$scope.modalScope.alert( "Error", err.message, "error") 
		} )
		.finally( function() {
			if( !$scope.isError ) {
				$scope.modalScope.close();
			}
		} )
	};
	
	$scope.getPageData = function() {
		
		var go = false;
		if( $scope.dateFrom && $scope.dateTo ) {
			if( moment($scope.dateFrom, 'YYYY-MM-DD h:mm:ss').toDate().getTime() > moment($scope.dateTo, 'YYYY-MM-DD h:mm:ss').toDate().getTime() ) {
				if( !$scope.dateTo && !$scope.dateFrom ) {
					go = true;
				} else {
					alert( tr.incorrectFilterInterval );
				}
			} else {
				go = true
			}
		} else {
			if( !$scope.dateFrom && !$scope.dateTo ){
				go = true
			}
			if( $scope.dateFrom && !$scope.dateTo ){
				$scope.dateTo = moment($scope.dateFrom, 'YYYY-MM-DD h:mm:ss').add(10, 'days').format('YYYY-MM-DD h:mm:ss');
				go = true;
			}
			if( !$scope.dateFrom && $scope.dateTo ){
				$scope.dateFrom = moment($scope.dateTo, 'YYYY-MM-DD h:mm:ss').add(-10, 'days').format('YYYY-MM-DD h:mm:ss');
				go = true;
			}
		}
		if( go ) {
			$scope.modalScope.loading( "Waiting..." );
			$scope.isError = false;
			return Promise.resolve( jQ.ajax({
				type: "POST",
				url: urlPrefix,
				data: {
					'func'			:	"pawdnotificationsadmin.getSendLogPageData",
					'currentPage'	:	$scope.currentPage,
					'docNameFilter'	:	$scope.docNameFilter,
					'dateTo'	:	$scope.dateTo,
					'dateFrom'	:	$scope.dateFrom
				}
			} ) )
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
				$scope.modalScope.alert( "Error", err.message, "error") 
			} )
			.finally( function() {
				if( !$scope.isError ){
					$scope.modalScope.close();
				}
			})
		}
	};
	
	$scope.getFilteredDocNameData = function() {
		$scope.currentPage = 1;
		$scope.getPageData();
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
	
	$scope.decodeURIComponent = function( val ) {
		return decodeURIComponent( val )
	};
	jQ( "#DateFromSelector" ).datetimepicker({ 
		dateFormat: 'yy-mm-dd', 
		timeFormat: 'hh:mm',
		changeYear: true,
		changeMonth: true,
		showButtonPanel: true,
		onSelect: function(dateText, inst) { 
			$scope.dateFrom = dateText//moment( dateText, 'DD.MM.YYYY, h:mm:ss' ).format('YYYY-MM-DD h:mm:ss');
		},
		onChangeMonthYear: function(dateText, inst) { 
			$scope.dateFrom = jQ( "#DateFromSelector" ).val();
		}
	});	
	jQ( "#DateToSelector" ).datetimepicker({ 
		dateFormat: 'yy-mm-dd', 
		timeFormat: 'hh:mm',
		changeYear: true,
		changeMonth: true,
		showButtonPanel: true,
		onSelect: function(dateText, inst) { 
			$scope.dateTo = dateText//moment( dateText, 'DD.MM.YYYY, h:mm:ss' ).format('YYYY-MM-DD h:mm:ss');
		},
		onChangeMonthYear: function(dateText, inst) { 
			$scope.dateTo = jQ( "#DateToSelector" ).val()
		}
	});	
})
app.directive('maincontent', function ($window) {
	return function (scope, element) {
		var w = angular.element($window);
		scope.getWindowDimensions = function () {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		scope.$watch(scope.getWindowDimensions, function (newValue, oldValue) {
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			scope.style = function () {
				return {
					//'width': (newValue.w - 25),
					'height': (newValue.h - 300)
				};
			};
		}, true);
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){ 
			scope.$apply();
		});
	}
})