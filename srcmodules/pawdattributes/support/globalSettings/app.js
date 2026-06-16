var app = angular.module('App', ['MavAngularDirectives']);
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
app.controller('mainCtrl', function($scope, $timeout ) {
	$scope.modalScope = null;
	$scope.existsClassifications = existsClassifications;
	$scope.settings = settings;
	if( !$scope.settings ) {
		$scope.settings = {
			classMain: null,
			classCON: null,
			classCOC: null,
			classPOC: null
		}
	}
	$scope.saveSettings = function() {
		$scope.modalScope.loading( "Waiting..." );
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"pawdatrributesadmin.globalsettingssave",
				"data"	: 	JSON.stringify( $scope.settings )
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert( "", res.errMsg, "message")	
			} else {
				throw new Error( res.errMsg )
			}
		} )	
		.caught( function( err ) {
			$scope.modalScope.alert( "", err.message, "error")
		} )
	};
	$scope.init = function() {
		setTimeout( function(){ $scope.$apply(); } );
	};
	$timeout(function() {
		$scope.init();
	});
} );