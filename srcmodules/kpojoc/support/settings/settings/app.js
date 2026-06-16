var app = angular.module('myApp', ['MavAngularDirectives']);
/*
app.config(['$compileProvider', function ($compileProvider) { 
	$compileProvider.debugInfoEnabled(false); 
}]);*/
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
					'height': ( newValue.h - 275 ),
				};
			};
		}, true);
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind('load', function( e ){ 
			scope.$apply();
		});
	};
});

app.directive('datacontent', function ($window) {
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
					 'height': ( newValue.h - 315 ),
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
app.directive('datacontent1', function ($window) {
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
					 'height': ( newValue.h - 355 ),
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
app.directive('datacontent2', function ($window) {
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
					 'height': ( newValue.h - 340 ),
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

app.controller( 'MainCtrl', function( $scope, $timeout, $controller ) {
	
	gv_vars.controllerInstances['MainCtrl'] = $scope;
	$scope.panelsIds = [
		{pan:'JOCResolutionsPanel',con:'JOCResolutionsCtrl'},
		{pan:'ConComPanel',con:'ConComCtrl'},
		{pan:'OpComPanel',con:'OpComCtrl'},
		{pan:'CommonSettingsPanel',con:'CommonSettingsCtrl'}];
	
	$scope.tabClick = function( panelId ) {
		var i;
		for (i=0; i < $scope.panelsIds.length; i++ ) {
			var pan_id = $scope.panelsIds[i].pan;
			if( pan_id !== panelId ){
				$("#" + pan_id ).removeClass( "active" );
				$("#c_" + pan_id ).addClass("hidden");
			} else {
				$("#" + pan_id  ).addClass( "active" );
				$("#c_" + pan_id ).removeClass( "hidden" );
				gv_vars.controllerInstances[$scope.panelsIds[i].con].init();
			}
		};
	};
} );
