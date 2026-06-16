var app = angular.module('RegulatorySafetyApp', ['MavAngularDirectives']);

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
					'height': ( newValue.h - 300 ),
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
	$scope.gv = gvars;
	$scope.tr = translates;
	$scope.settings = {};
	$scope.wPopUpWindow = null;
	$scope.existsCategories = gvars.existsCategories;
	$scope.existsClassifications = gvars.existsClassifications;
	$scope.existsDictionaries = gvars.existsDictionaries;
	
	$scope.getAttrsOfCategory = function( catId ) {
		if( catId ){
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gvars.url,
				data: {
					"func"	:	"sscommon.getAttrsOfCategory",
					'CatID'	:	catId
				}
			} ) )
			.then( function( res ) {
				if( res.OK ) {
					var attrsList = res.value;
					return attrsList;
				} else {
					throw new Error( res.errMsg );
				}
			} )
		} else {
			return Promise.resolve( null );
		}
	};
	
	$scope.changeCategory = function( catID ) {
		$scope.modalScope.loading( "Waiting..." );
		return $scope.getAttrsOfCategory( catID )
		.then( function( data ) {
			$scope.AttrsInCategory = data;
			$scope.modalScope.close();
			return true;
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
		.finally( function() {
			setTimeout( function(){ $scope.$apply(); } );
		} )
	};
	
	$scope.saveSettings = function(){
		if( $scope.settings ) {
			
			var newObj = $.extend( true, {}, $scope.settings );
			
			$scope.modalScope.loading( "Waiting..." );
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gvars.url,
				data: {
					"func"	:	"kpointegration.saveRegulatorySafetySettings",
					"data"	:	JSON.stringify( newObj )
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.alert( "Message", translates.successfullySaved, "message");
					return null;
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				setTimeout( function() { $scope.$apply(); } );
			} )
		}
	};
	$scope.init = function() {
		
		$scope.settings = gvars.settings;
		
		if( Object.keys( $scope.settings ).length == 0 ){
			return true;
		}
		
		$scope.modalScope.loading( "Waiting..." );
		return Promise.all( [	$scope.getAttrsOfCategory( $scope.settings.RegulatorySafetyCategoryID ) ] )
		.spread( function( attributes ) {
			$scope.AttrsInCategory = attributes;
		} )
		.then( function() {
			$scope.modalScope.close();
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
		.finally( function() {
			setTimeout( function() { $scope.$apply(); } );
		} )
	};
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope.init();
		}
	}, 10 );
} )
