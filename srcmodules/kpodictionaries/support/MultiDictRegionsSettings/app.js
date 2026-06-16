var app = angular.module('myApp', ['MavAngularDirectives']);

app.directive('maincontent', function ($window) {
	return function ( scope, element ) {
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
		
		w.bind("load", function( e ){
			scope.$apply();
		});
	};
});

app.controller( 'customersCtrl', function( $scope, $timeout ) {
	
	$scope.settingsData = [];
	$scope.changed = false;
	$scope.wPopUpWindow = null;
	$scope.modalScope = null;
	$scope.existsCategories = gv.existsCategories;
	
	$scope.addSettingsRow = function() {
		$scope.settingsData.push( {
			"categoryId" : null,
			"attributeId" : null,
			"dictionaryField" : "",
			"tableName" : "",
			"teblePK" : "",
			"regionPostfix" : "",
			"attributesList":[],
			"dictionaryFields":[] } );
		$scope.changed = true;
	};
	
	$scope.deleteSettingsRow = function( key ) {
		var row = _.remove($scope.settingsData, { "$$hashKey":key } );
		$scope.changed = true;
	};
	
	$scope.getDicFieldsByAttr = function( category, attribute ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv.urlPrefix,
			data: {
				"func"	:	"kpodictionaries.getDicFieldsByAttr",
				'CatID'	:	category,
				'AttrID':	attribute 
			}
		} ) )
		.then( function( res ) {
			return res
		} )
	};
	
	$scope.changeAttribute = function( key, category, attribute ) {
		var row;
		if( $scope.checkUnique( key ) ) {
			return $scope.getDicFieldsByAttr ( category, attribute )
			.then( function( res ) {
				if( res.ok ) {
					$scope.changed = true;
					var row = _.find( $scope.settingsData, { "$$hashKey": key } );
					if( row ) {
						console.log( res )
						row.tableName = res.tableName;
						row.teblePK = res.teblePK; 
						row.dictionaryFields = res.data;
					}
					return null;
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				row = _.find( $scope.settingsData, { "$$hashKey": key } );
				if( row ) {
					row.attributeId = null;
				};
				$scope.modalScope.alert( translates.message, err.message, "error") 
			} )
			.finally( function() {
				setTimeout( function(){ $scope.$apply(); } );
			} )
		} else {
			row = _.find( $scope.settingsData, { "$$hashKey": key } );
			if( row ) {
				row.attributeId = null;
				setTimeout( function(){ $scope.$apply(); } );
			}
		}
	};
	
	$scope.changeCategory = function( key, value ) {
		if( $scope.checkUnique( key ) ) {
			return $scope.getAttrsOfCategory( value )
			.then( function( data ) {
				$scope.changed = true;
				var row = _.find( $scope.settingsData, { "$$hashKey": key } );
				if( row ) {
					row.attributesList = data;
				}
				return true
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( translates.message, err.message, "error");
			} )
			.finally( function() {
				setTimeout( function(){ $scope.$apply(); } );
			} )
		} else {
			var row = _.find( $scope.settingsData, { "$$hashKey": key } );
			if( row ) {
				row.categoryId = null;
				setTimeout( function(){ $scope.$apply(); } );
			}
		}
	};
	
	$scope.changeDictField = function( key ) {
		if( !$scope.checkUnique( key ) ) {
			var row = _.find( $scope.settingsData, { "$$hashKey": key } );
			if( row ) {
				row.dictionaryField = null;
				setTimeout( function(){ $scope.$apply(); } );
			}
		}
	};
	
	$scope.checkUnique = function( key ) {
		var row = _.find( $scope.settingsData, { "$$hashKey": key } );
		if( row ){
			for( r in $scope.settingsData ){
				var item = $scope.settingsData[r];
				if( item.$$hashKey != row.$$hashKey ) { //skip itself
					if( item.categoryId && item.attributeId && item.dictionaryField ) {
						if( item.categoryId == row.categoryId && 
							item.attributeId == row.attributeId && 
							item.dictionaryField == row.dictionaryField ) {
							$scope.modalScope.alert( translates.message, "Selected value is't unique.", "error") 
							return false
						}
					}
				}
			}
		}
		return true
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
	
	$scope.refreshData = function() {
		window.location.reload( true );
	};
	
	$scope.saveSettings = function() {
		var settings = $.extend(true, [], $scope.settingsData );
		_.forEach( settings, function( obj ) {
			delete obj['$$hashKey'];
			delete obj['attributesList'];
			delete obj['dictionaryFields'];
		} );
		return Promise.resolve( $.ajax({
			type: "POST",
			url: gv.urlPrefix,
			data: {
				"func"	:	"kpodictionaries.SaveMultiDictRegionsSettings",
				'data'	:	JSON.stringify( settings )
			}
		}) )
		.then( function( res ){
			if( !res.ok ) {
				throw new Error( res.errMsg );
			} else {
				$scope.modalScope.alert( translates.message, translates.successfullySaved, "message");	
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( translates.message, err.message, "error") 
		} )
		.finally( function() {
			setTimeout( function(){ $scope.$apply(); } );
		} )
	};
	
	$scope.init = function() {
		$scope.changed = false;
		if( gv.settings ) {
			$scope.modalScope.loading( "Waiting...");
			return Promise.map( gv.settings, function( item ) {	
				var cat = item.categoryId;
				if ( cat ) {
					return $scope.getAttrsOfCategory( cat )
					.then( function( res ){
						return { 
							"categoryId" : item.categoryId,
							"attributeId" : item.attributeId,
							"tableName" : item.tableName,
							"teblePK" : item.teblePK,
							"dictionaryField" : item.dictionaryField,
							"regionPostfix" : item.regionPostfix,
							"attributesList" : res,
							"dictionaryFields" : [] };
					})
				} else {
					return null;
				}
			})
			.then( function( data ) {
				return Promise.map( data, function( item ){
					return $scope.getDicFieldsByAttr( item.categoryId, item.attributeId )
					.then( function( fieldsData ) {
						if( fieldsData.ok ) {
							item.dictionaryFields = fieldsData.data;
						} else {
							item.dictionaryFields = [];
						}
						return item;
					} )
				} )
				.then( function( data ) {
					$scope.settingsData = data;
					$scope.modalScope.close();
					return true
				} );
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( translates.message, err.message, "error");
			} )
			.finally( function() {
				setTimeout( function(){ $scope.$apply(); } );
			} )
		}
	};
	
	$scope.help = function() { 
		$scope.modalScope.alert( translates.help, translates.helpMes1 + " " + translates.helpMes2 + " " + translates.helpMes3, "message");
	};
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			
			$scope.init();
		}
	}, 10 );
});