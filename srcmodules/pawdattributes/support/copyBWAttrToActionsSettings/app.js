var app = angular.module('copySettings', ['MavAngularDirectives']);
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
		}, true );
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function( e ){ 
			scope.$apply();
		});
	};
});

app.controller('mainCtrl', function( $scope, $timeout ) {
	$scope.categoriesList = ( gv.categoriesList )?gv.categoriesList:[];
	if( gv.initSettings ) {
		$scope.settings = gv.initSettings;
	}
	$scope.getAttrsOfCategory = function( catId ) {
		return Promise.resolve( $.ajax({
			type: "POST",
			url: gv.urlPrefix,
			data: {
				"func"		:	"sscommon.getAttrsOfCategory",
				'CatID'		:	catId
			}
		} ) )
		.then( function( res ){
			if( res.OK ) {
				var attrsList = res.value;
				return attrsList;
			} else {
				throw new Error( res.errMsg );
			}
		} )
	};
	
	$scope.categoryChange = function( prefix, catId ) {
		$scope.modalScope.loading( "Waiting...");
		return $scope.getAttrsOfCategory( catId )
		.then( function( res ){
			res =_.sortByAll(res, ['DisplayName']);
			$scope.settings[prefix + "AttributeList"] = res;
			$scope.settings[prefix + "Attribute"] = null;
			$scope.modalScope.close();
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
		.finally( function(){
			setTimeout( function() { $scope.$apply(); } );
		} );
	};
	
	$scope.saveSettings = function() {
		$scope.modalScope.loading( "Waiting...");
		return Promise.resolve( $.ajax({
			type: "POST",
			url: gv.urlPrefix,
			data: {
				"func"			:	"pawdatrributesadmin.copyBWAttrToActionsSaveSettings",
				"settings"		:	JSON.stringify( $scope.settings )
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.close();
				window.location.reload();
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error")
		})
		.finally( function(){
			setTimeout(function(){ $scope.$apply(); });
		})
	}
});