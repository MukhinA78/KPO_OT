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
                     'width': '100%',
                     'height': ( newValue.h - 270 ),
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

app.controller('settingsCtrl', function($scope, $timeout ) {
	$scope.createNewFolders = function(){
		$scope.modalScope.loading( "Waiting..." );
		
		Promise.resolve( $.ajax({
			type: "POST",				
			url: urlPrefix,
			data: {
				"func"	:	"kpojoc.CreateYearFoldersData",
				"yearTo"	: $scope.yearTo,
				"yearFrom"	: $scope.yearFrom
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert("", "Folders successfuly created", "message");
			} else {
				throw new Error( res.errMsg );
			}
		})
		.caught( function( err ) {
			$scope.modalScope.alert("Error", err.message, "error");
		})
		.finally( function(){
			
		});
	}
	
	$timeout( function() {
		
		$scope.$apply();
	});
});