var app = angular.module('mapApp', ['MavAngularDirectives'] );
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
	$scope.existsClassifications = existsClassifications;
	$scope.existsCategories = existsCategories;
	$scope.settingsData = [];
	$scope.changed = false;
	$scope.modalScope = null;
	
	$scope.addSettingsRow = function() {
		$scope.settingsData.push({
			classification:null,
			oldClassification:null,
			categories:[]
		});
		$scope.changed = true;
	};
	
	$scope.deleteSettingsRow = function( key ){
		var row = _.remove( $scope.settingsData, { "$$hashKey":key } );
		$scope.settingsForm.$valid = true;
		$scope.changed = true;
	};
	
	$scope.addCategoryToRow = function( key ) {
		var row = _.find( $scope.settingsData, { "$$hashKey":key } );
		if( row ) {
			$scope.changed = true;
			row.categories.push( { "categoryId" : null, "oldCategoryId": null } );
		}
	};
	
	$scope.deleteCategoryOfRow = function( settingsKey, catKey ){
		var settingItem = _.find( $scope.settingsData, { "$$hashKey": settingsKey } );
		if( settingItem ) {
			settingItem.changed = true;
			$scope.settingsForm.$valid = true;
			var attributeRow = _.remove( settingItem.categories, { "$$hashKey": catKey } );
			setTimeout( function(){ $scope.$apply(); } );
		}
	};
	
	$scope.changeClassification = function( key, old ) {
		var row =_.find( $scope.settingsData, {"$$hashKey": key} );
		if( row ) {
			var check = _.find( $scope.settingsData, function(o) { return ( o.classification == row.classification && o.$$hashKey != key ); } );
			if( check ) {
				row.classification = ( old || old == 0 ) ? old : null;
				setTimeout( function(){ 
					alert( translates.classificationIsExist ) 
				}, 200 );
			} else {
				row.oldClassification = row.classification;
				$scope.changed = true;
			}
		}
	};
	
	$scope.changeCategory = function( key, catKey, old ){
		var row =_.find( $scope.settingsData, {"$$hashKey": key} );
		if( row ) {
			var cat = _.find( row.categories, {"$$hashKey": catKey} );
			if( cat ) {
				var check = _.find( row.categories, function(o) { return ( o.categoryId == cat.categoryId && o.$$hashKey != catKey ); } );
				if( check ) {
					cat.categoryId = ( old || old == 0 ) ? old : null;
					setTimeout( function(){ 
						alert( translates.categoryIsExist );
					}, 200 );
				} else {
					cat.oldCategoryId = cat.categoryId;
					$scope.changed = true;
				}
			}
		}
	};
	
	$scope.saveData = function( data ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"pawdatrributesadmin.saveCategoryMapSettings",
				"data" : JSON.stringify( ( data )? data: [] )
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.changed = false;
				setTimeout( function(){ 
					alert( translates.successfullySaved );
				}, 200 );
			} else {
				throw new Error( res.errMsg );
			}
		} )	
		.caught( function( err ) {
			setTimeout( function(){ 
				alert( err.message );
			}, 200 );
		} )
		.finally( function() {
			setTimeout( function(){ 
				$scope.$apply();
			}, 200 );
		} )
	};
	
	$scope.submitSettings = function() {
		var isNoFillingCategories = false;
		if( $scope.settingsForm.$valid ){
			$scope.settingsForm.$valid = false;
			var newObj = $.extend(true, [], $scope.settingsData );
			_.forEach( newObj, function( cat ) {
				if( cat.categories && cat.categories.length > 0 ) {
					_.forEach( cat.categories, function( cat ) {
						if( cat['$$hashKey'] ) {
							delete cat['$$hashKey'];
						}
					} );
					if( cat['$$hashKey'] ) {
						delete cat['$$hashKey'];
					}
				} else {
					isNoFillingCategories = true;
				}
			} );
			if( !isNoFillingCategories ) {
				$scope.saveData( newObj );
				$scope.changed = false;
			} else {
				alert( translates.isNoFillingCategoriesQuest );
			}
		}
	};
	
	$scope.init = function() {
		$scope.modalScope.loading( "Waiting...");
		return Promise.resolve( $.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"pawdatrributesadmin.getCategoryMapSettings"
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.settingsData = ( res.data ) ? res.data : [];
			} else {
				//throw new Error( res.errMsg );
				$scope.settingsData = [];
			}
			$scope.modalScope.close()
		} )	
		.caught( function( err ) {
			setTimeout( function(){
				$scope.modalScope.alert( "error", err.message, "error");
			}, 200 );
		} )
		.finally( function() {
			setTimeout( function(){
				$scope.$apply();
			}, 200 );
		} )
	};
	
	$timeout(function() {
		$scope.init();
	});
});

