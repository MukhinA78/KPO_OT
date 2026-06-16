var app = angular.module( 'logApp', [] );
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
            		 'width': '100%',
                     'height': ( newValue.h - 270 )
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
});
app.directive('ngIf', function() {
    return {
        link: function(scope, element, attrs) {
        	if(scope.$eval(attrs.ngIf)) {
                // remove '<div ng-if...></div>'
                //element.replaceWith(element.children())
            } else {
                element.replaceWith('')
            }
        }
    }
});

app.controller( 'logCtrl', function( $scope, $http, $q ) {
	$scope.logRecords = dataRecords
	$scope.countRecords = 0;
	$scope.countRecords = countRecords;
	$scope.currentPage = currentPage;
	$scope.pageCount = pageCount;
	$scope.documentFilter = "";
	$scope.bwsFilter = "";
	$scope.statusFilter = null;
	$scope.dateFrom = "";
	$scope.pageOfStr = $scope.currentPage + "/" + $scope.pageCount;
	
	$scope.clearFiltered = function() {
		$scope.currentPage = 1;
		$scope.documentFilter = "";
		$scope.bwsFilter = "";
		$scope.statusFilter = null;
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
			$( '#fade_load' ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn(1);
			return Promise.resolve( $.ajax({
				type: "POST",				
				url: urlPrefix,
				data: {
					'func'				:	"pawdatrributesadmin.getProcurementContractsProfileLogPageData",
					'currentPage'		:	$scope.currentPage,
					'documentFilter'	:	$scope.documentFilter,
					'statusFilter'		:	$scope.statusFilter,
					'bwsFilter'			:	$scope.bwsFilter,
					'dateTo'	:	$scope.dateTo,
					'dateFrom'	:	$scope.dateFrom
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
				alert( err.message );
			} )
			.finally( function() {
				$( '#fade_load' ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut(1);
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
		var go = confirm( tr.AreYouShure )
		if( go ) {
			return Promise.resolve( $.ajax({
				type: "POST",				
				url: urlPrefix,
				data: {
					'func'			:	"pawdatrributesadmin.deleteAllProcurementContractsProfileLogPageData"
				}
			} ) )
			.then( function( res ){
				return $scope.getPageData();
			} )
			.caught( function( err ) {
				alert( err.message );
			} )
			.finally( function() {
				$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
			} )		
		}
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
			$scope.dateFrom = dateText//moment( dateText, 'DD.MM.YYYY, h:mm:ss' ).format('YYYY-MM-DD h:mm:ss');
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
			$scope.dateTo = dateText//moment( dateText, 'DD.MM.YYYY, h:mm:ss' ).format('YYYY-MM-DD h:mm:ss');
		},
		onChangeMonthYear: function(dateText, inst) { 
			$scope.dateTo = $( "#DateToSelector" ).val()
		}
	});	
} );