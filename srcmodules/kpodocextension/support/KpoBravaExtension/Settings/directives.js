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
					'height' : ( newValue.h - 273 ),
				};
			};
			
			scope.styleTabs = function() {
				
				return {
					'width' : newValue.w -200
				};
			};
			styleDataContentWithoutTool = function() {
				 return {
					'width' : '100%',
					'height' : ( newValue.h - 316 + 30 ),
				 };
			};
			
			scope.styleDataContent = function() {
				 return {
					'width' : '100%',
					'height' : ( newValue.h - 316 ),
				 };
			};
			
			scope.styleDataContent2 = function() {
				 return {
					'width' : '100%',
					'height' : ( newValue.h - 316 - 30 - 23 ),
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