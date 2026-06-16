var app = angular.module('myApp', ['MavAngularDirectives']);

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
                     'width': '80%',
                     'height': ( newValue.h - 200 ),
                 };
            };
        }, true);        
        w.bind('resize', function () {
            scope.$apply();
        });
        
        w.bind("load", function(e){ 
        	scope.$apply();
        });
    };
});

app.controller( 'customersCtrl', function( $scope, $timeout ) {
	$scope.gv = gv_vars;
	$scope.goToPreviewPage = function(){
		window.location.href = $scope.gv.nextUrl;
	}
	$scope.startMerge = function(){
		$scope.modalScope.loading( "Waiting..." );
		return Promise.resolve( $.ajax({
			type: "POST",				
			url	: $scope.gv.urlPrefix,
			data: {
				"func"	:	"kpodocex.startMergeProcess",
				'coverID':$scope.gv.coverID,
				'masterID':$scope.gv.masterID,
				'nextUrl':$scope.gv.nextUrl
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				if( res.message ) {
					setTimeout( function(){ 
						$scope.modalScope.alert( "", res.message );
					}, 200 );
				} else {
					setTimeout( function(){ 
						$scope.modalScope.alert( "", "Merge has been successfuly complited." );
					}, 200 );
				}
			} else {
				throw new Error( res.errMsg );
			}
		} )	
		.caught( function( err ) {				
			setTimeout( function(){ 
				$scope.modalScope.alert( "Error", err.message );
			}, 200 );
		} )
		.finally( function() {
			setTimeout( function(){ 
				$scope.$apply();
			}, 200 );
		} )
	}
} )