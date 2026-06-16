var app = angular.module('deleteCategoryForPOCApp', []);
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
					 'height': (newValue.h - 270)
				 };
			};
		}, true);		
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){ 
			scope.$apply();
		});
	}
});

app.controller('mainCtrl', function($scope, $http, $q ) {
	$scope.categoriesList = ( categoriesList && categoriesList.OK )?categoriesList.value:[];
	$scope.deletedDefAttrCategoryAttributeList = [];
	$scope.settings = {};
	$scope.settings.deletedCategory = null;
	$scope.settings.deletedDefAttrCategory = null;
	$scope.settings.deletedDefAttrCategoryAttribute = null;
	$scope.settings.deletedDefAttrValue = null;
	if( initSettings ) {
		$scope.settings = initSettings;
	};
	
	$scope.getAttrsOfCategory = function( catId ) {
		return Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"sscommon.getAttrsOfCategory",
				'CatID'	:	catId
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
		$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
		return $scope.getAttrsOfCategory( catId )
		.then( function( res ){
			res =_.sortByAll(res, ['DisplayName']);
			$scope.settings[prefix + "AttributeList"] = res;
			$scope.settings[prefix + "Attribute"] = null;
		} )
		.caught( function( err ) {
			alert( err.message );
		} )
		.finally( function(){
			setTimeout(function(){ $scope.$apply(); });
			$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
		} );
	};
	
	$scope.saveSettings = function() {
		$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
		return Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"		:	"pawdadminpatches.saveDeleteCategorySettings",
				'settings'	:	JSON.stringify( $scope.settings )
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				window.location.reload();
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			alert( err.message );
		} )
		.finally( function(){
			setTimeout(function(){ $scope.$apply(); });
			$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
		} )
	}
});