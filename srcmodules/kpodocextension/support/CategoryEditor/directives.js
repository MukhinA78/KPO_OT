angular.module( "Directives", ["ng"] )

.directive('maincontent', function ( $window ) {
	
	return function ( scope, element ) {
		
		var w = angular.element($window);
		scope.getWindowDimensions = function () {
			return {
				'h' : w.height(),
				'w' : w.width()
			};
		};
		scope.$watch(scope.getWindowDimensions, function (newValue, oldValue) {
			
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			
			scope.style = function() {
				
				return {
					'width' : '100%',
					'height' : ( newValue.h - 273 - 40 - 40 ),
				};
			};
			
			scope.styleDataContent = function() {
				 return {
					'width' : '100%',
					'height' : ( newValue.h - 273 )
				 };
			};
		}, true );
		w.bind( 'resize', function() {
			scope.$apply();
		});
		
		w.bind( 'load', function( e ){ 
			scope.$apply();
		});
	};
} )