var app = angular.module('searchRegionCastomisationApp', ['MavAngularDirectives']);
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
					'height': (newValue.h - 280)
				};
			};
		}, true );
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){
			scope.$apply();
		});
	}
});

app.controller('mainCtrl', function($scope, $timeout ) {
	$scope.categoriesList = ( categoriesList && categoriesList.OK )?categoriesList.value:[];
	$scope.deletedDefAttrCategoryAttributeList = [];
	$scope.modalScope = null;
	$scope.settings = [ {
		category: null,
		attribute:null
	} ];
	$scope.init = function() {
		if( initSettings ) {
			$scope.modalScope.loading( "Waiting...");
			Promise.map( initSettings, function( item ){
				return $scope.getAttrsOfCategory( item.category )
				.then( function( res ) {
					item["attributeList"] = res;
					return item
				} )
			} )
			.then( function( res ) {
				$scope.settings = res;
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "error", err.message, "error");
			} )
			.finally( function(){
				setTimeout( function(){ $scope.$apply(); } );
			} );
		}
	};
	
	$scope.getAttrsOfCategory = function( catId ) {
		return Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				'func'	:	"sscommon.getAttrsOfCategory",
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
	
	$scope.categoryChange = function( key ) {
		var row = _.find( $scope.settings, { "$$hashKey":key } );
		if( row ) {
			$scope.modalScope.loading( "Waiting...");
			return $scope.getAttrsOfCategory( row.category )
			.then( function( res ){
				res =_.sortByAll(res, ['DisplayName']);
				row.attributeList = res;
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "error", err.message, "error");
			} )
			.finally( function(){
				setTimeout( function(){ $scope.$apply(); } );
			} );
		}
	};
	
	$scope.addSettingsRow = function(){
		$scope.settings.push({
			category: null,
			attribute:null
		});
		setTimeout(function(){ $scope.$apply(); });
	};
	
	$scope.delSettingsRow = function( key ){
		var row = _.find( $scope.settings, { "$$hashKey":key } );
		if( row ) {
			var attributeRow = _.remove( $scope.settings, { "$$hashKey": key } );
		}
	};
	
	$scope.saveSettings = function() {
		$scope.modalScope.loading( "Waiting..." );
		var savedData = [];
		if( $scope.settings ){
			var newData = $.extend(true, [], $scope.settings );
			_.forEach( newData, function( data ) {
				if( data ){
					if( data["attribute"] && data["category"] ){
						if( data['$$hashKey'] ) {
							delete data['$$hashKey'];
						}
						if( data['attributeList'] ) {
							delete data['attributeList'];
						}
						savedData.push( data );
					}
				} 
			} );
		}
		return Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"		:	"pawdadminpatches.saveCasomistionSearchsettings",
				'settings'	:	JSON.stringify( savedData )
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
			$scope.modalScope.alert( "error", err.message, "error");
		})
		.finally( function(){
			setTimeout( function(){ $scope.$apply(); } );
		})
	};
	
	$timeout(function() {
		$scope.init();
	});
});