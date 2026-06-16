
var app = angular.module('aksPrcCopyBWPRApp', ['MavAngularDirectives']);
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
					 'width': ( newValue.w - 25 ),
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
app.controller( 'mainCtrl', function( $scope, $timeout ) {
	$scope.modalScope = null;
	
	$timeout(function() {
		$scope.$watch('modalScope', function() {
			if( $scope.modalScope ) {
				$scope.modalScope.loading( "Waiting..." );
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func"	:	"pawdattributes.doCopyBWStructure",
						"objID": gv.objId
					}
				} ) )
				.then( function( res ){
					if( res.ok ) {
						return $scope.modalScope.alert( translates.message, translates.copySuccess, "message")
						.then( function( ret ) {
							window.location.href = gv.nextUrl;
						} )
					} else {
						throw new Error( res.errMsg )
					}
				} )	
				.caught( function( err ) {
					$scope.isError = true;
					$scope.modalScope.confirm( translates.message, err.message, "error")
					.then( function( ret ) {
						window.location.href = gv.nextUrl;
					} )
				} )	
			}
		} )
	});
} );