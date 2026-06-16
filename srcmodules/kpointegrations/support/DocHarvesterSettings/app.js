var app = angular.module('harvesterSettingsApp', ['MavAngularDirectives']);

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
					 'height': (newValue.h - 300),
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
app.controller('mainCtrl', function($scope, $timeout) {
	
	$scope.tr = translates;
	$scope.settings = (gvars.settings)?gvars.settings:{harvesterURL:"",clients:[]};
	
	$scope.addClient= function(){
		
		$scope.counter++
		$scope.settings.clients.push({"id" : "--Client ID--", "password" : "--Client Password--", "description" : ""});
		setTimeout(function(){$scope.$apply();})
	};
	
	$scope.saveSettings = function() {
		
		if ($scope.settings) {
			$scope.modalScope.loading( "Waiting..." );
			return Promise.resolve($.ajax({
				type: "POST",
				url	: gvars.url,
				data:{
					"func" : "kpointegration.saveDocHarvesterSettings",
					"data" : JSON.stringify($scope.settings)
				}
			}))
			.then(function(res) {
				
				if (res.ok) {
					
					$scope.modalScope.close();
					$scope.modalScope.alert( "", $scope.tr.successfullySaved, "message");
				} else {
					throw new Error( res.errMsg );
				}
			})
			.caught( function( err ) {
				
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
		}
	};
	
	$scope.deleteRow = function(index) {
		
		$scope.settings.clients.splice(index, 1);
		setTimeout(function(){$scope.$apply();})
	};
	
	$scope.init = function() {
		
		console.log(gvars.settings);
	};
	
	$scope.initInterval = window.setInterval(function() {
		
		if($scope.modalScope && $scope.modalScope.loading) {
			window.clearInterval($scope.initInterval);
			$scope.init();
		}
	}, 10);
})
