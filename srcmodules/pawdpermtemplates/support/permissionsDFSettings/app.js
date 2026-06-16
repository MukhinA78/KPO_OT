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
					'overflow-x': 'hidden',
					'overflow-y': 'auto'
				 };
			};
			scope.style1 = function () {
				return {
					'overflow-x': 'hidden',
					'overflow-y': 'auto',
					'min-height':200,
					'height': ( newValue.h - 270 - 30 - 40 ),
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
	$scope.dataChange = false;
	$scope.existsClassifications = existsClassifications;
	$scope.existsCategories = existsCategories;
	$scope.settings = {};
	$scope.logingChange = function(){
		$scope.saveEnabled = true;
		$scope.dataChange = true;
		setTimeout( function(){ $scope.$apply(); } );
	};
	$scope.getAttrsOfCategory = function( catId ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv.urlPrefix,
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
	};
	
	$scope.changeAttribute = function( key ) {
		$scope.dataChange = true;
	};
	
	$scope.changeCategory = function( key, value ) {
		var isError = false;
		$scope.modalScope.loading( "Waiting..." );
		return $scope.getAttrsOfCategory( value )
		.then( function( data ) {
			$scope.dataChange = true;
			$scope[key + "Attributes"] = data;
			return true
		} )
		.caught( function( err ) {
			isError = true;
			$scope.modalScope.alert( "Error", err.message, "error" );
		} )
		.finally( function() {
			if( !isError ) {
				$scope.modalScope.close();
			}
			setTimeout( function(){ $scope.$apply(); } );
		} )
	};
	$scope.saveSettings = function() {
		var isError = false;
		$scope.modalScope.loading( "Waiting..." );
		return Promise.resolve( $.ajax({
			type: "POST",
			url: gv.urlPrefix,
			data: {
				"func"	:	"pawdpermtemplatesadmin.saveDFSettings",
				"data" : JSON.stringify( ( $scope.settings )? $scope.settings: [] )
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.changed = false;
				setTimeout( function(){ 
					$scope.modalScope.alert( "Message", gv.translates.successfullySaved, "message" );
				}, 200 );
			} else {
				throw new Error( res.errMsg );
			}
		} )	
		.caught( function( err ) {	
			isError = true;
			$scope.modalScope.alert( "Error", err.message, "error" );
		} )
		.finally( function() {
			setTimeout( function(){ 
				$scope.$apply();
			}, 200 );
		} )
	};
	
	$scope.showLog = function() {
		window.location.href = gv.urlPrefix + "?func=pawdpermtemplatesadmin.logDF"
	};
	
	$scope.init = function() {	
		if( settings ) {
			$scope.modalScope.loading( "Waiting..." );
			$scope.settings = settings;
			var isError = false;
			return Promise.map( [ 
					$scope.settings.pONumberCategoryId, 
					$scope.settings.contractNumberCategoryId, 
					$scope.settings.contractCategoryId, 
					$scope.settings.distributionGroupsCategoryId,
					$scope.settings.searchObjCategoryId
			], function( cat ) {
				if( cat ) {
					return $scope.getAttrsOfCategory( cat )
					.then( function( res ) {
						return res
					} )
				} else {
					return null;
				}
			} )			
			.then( function( res ) {
				$scope.pONumberAttributes = res[0];
				$scope.contractNumberAttributes = res[1];
				$scope.contractAttributes = res[2];
				$scope.distributionGroupsAttributes = res[3];
				$scope.searchObjAttributes = res[4];
				$scope.modalScope.close();
				setTimeout( function(){ $scope.$apply(); } );
			} )
			.caught( function( err ) {
				isError = true;
				$scope.modalScope.alert( "Error", err.message, "error" );
			} )
		}
		
	};
	
	$scope.initInterval = window.setInterval(() => {
		if($scope.modalScope && $scope.modalScope.loading) {
			window.clearInterval($scope.initInterval);
			$scope.init();
		}
	}, 10);
});