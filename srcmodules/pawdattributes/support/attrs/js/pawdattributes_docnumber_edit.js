if (!Object.assign) {
	Object.defineProperty(Object, 'assign', {
		enumerable: false,
		configurable: true,
		writable: true,
		value: function(target, firstSource) {
			'use strict';
			if (target === undefined || target === null) {
			throw new TypeError('Cannot convert first argument to object');
			}
			
			var to = Object(target);
			for (var i = 1; i < arguments.length; i++) {
				var nextSource = arguments[i];
				if (nextSource === undefined || nextSource === null) {
					continue;
				}
				
				var keysArray = Object.keys(Object(nextSource));
				for (var nextIndex = 0, len = keysArray.length; nextIndex < len; nextIndex++) {
					var nextKey = keysArray[nextIndex];
					var desc = Object.getOwnPropertyDescriptor(nextSource, nextKey);
					if (desc !== undefined && desc.enumerable) {
						to[nextKey] = nextSource[nextKey];
					}
				}
			}
			return to;
		}
	});
}
var RuleCtrl = function ($scope, $http, $q) {
	angular.element(document).ready(function () {
		$scope.ruleItems = [];
		$scope.initData = commonData.Rule;
		$scope.ExistsCatData = commonData.ExistsCatData;
		$scope.addItemToRule = function() {
			$scope.ruleItems.push({
				"key": "",
				"location":{
					"bws"		:	false,
					"parent"	:	false,
					"current"	:	true
				},
				"attributeType"	:	null,
				"categoryId"	:	null,
				"attributes"	:	[],
				"sap": {
					"field"		:	null,
					"fields"	:	[]
				},
				"attributeId":null
			});
		};
		
		$scope.update = function() {
			var buf=[];
			var saveData = Object.assign([],$scope.ruleItems);
			_.forEach( saveData, function( item ) {
				if( !!item["sap"] ){
					buf.push( {
						"key": item.key,
						"location": item.location,
						"sap": {
							"field": item["sap"]["field"]
							//,"fields": item["sap"]["fields"],
						},
						"categoryId": item.categoryId,
						"attributeType": item.attributeType,
						"attributeId": item.attributeId
					});
				} else {
					buf.push( {
						"key": item.key,
						"location": item.location,
						"categoryId": item.categoryId,
						"attributeType": item.attributeType,
						"attributeId": item.attributeId
					});
				}
			});
			$("#Rule").val( JSON.stringify( buf ) );
			setTimeout( function(){ $scope.$apply(); } );
		};
		
		$scope.keyChange = function( rowKey ) {
			$scope.update();
		};
		
		$scope.locationChange = function( rowKey, who ) {
			var row = _.find( $scope.ruleItems, { "$$hashKey": rowKey } );
			if( row ) {
				if( row.location[who] == true ) {
					for ( var key in row.location ) {
						if( key != who ) {
							row.location[ key ] = !row.location[who]
						}
					}
					$scope.update();
				} else {
					row.location[who] = true;
				}
			}
		};
		
		$scope.getAttrsOfCategory = function( catId ) {
			return Promise.resolve( $.ajax({
				type: "POST",
				url: urlPrefix,
				data: {
					"func"	:	"pawdattributes.GetAttrsOfCategory",
					"CatID"	:	catId
				}
			}) )
			.then( function( res ){
				if( res.OK ) {
					return res.value;
				} else {
					throw new Error( res.ErrMsg );
				}
			} )
		};
		
		$scope.changeCategory = function( rowKey, old ) {
			var row = _.find( $scope.ruleItems, { "$$hashKey": rowKey } );
			if( row && row.categoryId ) {
				$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
				return $scope.getAttrsOfCategory( row.categoryId )
				.then( function( res ){
					res =_.sortByAll(res, ['DisplayName']);
					row.attributes = res;
					row.attributeId = null;
					row.attributeType = null;
					$scope.update();
				} )
				.caught( function( err ) {
					setTimeout( function(){ 
						alert( err.message );
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){ 
						$scope.$apply(); 
						setTimeout( function(){
							$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
						}, 200 );
					} );
				})
			}
		};
		
		$scope.changeAttribute = function( rowKey, old ) {
			var row = _.find( $scope.ruleItems, { "$$hashKey": rowKey } );
			if( row ) {
				var check = _.find( $scope.ruleItems, function(o) { 
					return (
						o.categoryId == row.categoryId && 
						o.attributeId == row.attributeId && 
						o.location.bws == row.location.bws &&
						o.location.parent == row.location.parent &&
						o.location.current == row.location.current &&
						o.$$hashKey != rowKey ); 
					});
				if( check ) {
					row.attributeId = ( old || old == 0 ) ? old : null;
					setTimeout( function(){ 
						alert( commonData.attributeIsExist ) 
					}, 200 );
				} else {
					row.oldAttributeId = row.attributeId;
				};
				var attr = _.find( row.attributes, { "ID": parseInt( row.attributeId, 10 ) } );
				if( attr ) {
					row.attributeType = attr.Type;
					if( !!!row['sap'] ) {
						row['sap'] = {};
					}
					row['sap']['fields'] = ( !!attr.DataMapping ) ? JSON.parse( attr.DataMapping ) : null;
				};
				$scope.update();
			}
		};
		
		$scope.deleteItemToRule = function( rowKey ) {
			_.remove( $scope.ruleItems, { "$$hashKey": rowKey } );
			$scope.update();
			setTimeout( function(){ $scope.$apply(); } );
		};
		
		$scope.init = function() {
			$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
			return Promise.map( $scope.initData, function( d ) {
				return $scope.getAttrsOfCategory( d.categoryId )
				.then( function( res ){
					res =_.sortByAll( res, ['DisplayName'] );
					var attrType, attr = _.find( res, { "ID": parseInt( d.attributeId ) } );
					if( attr ) {
						attrType = attr.Type;
					}
					
					attrType = ( attrType ) ? attrType.toString() : null;
					if( !!d["sap"] ) {
						d['sap']['fields'] = ( !!attr.DataMapping ) ? JSON.parse( attr.DataMapping ) : null;
						return {	
							"key": d.key,
							"location":d.location,
							"sap":d.sap,
							"categoryId":d.categoryId,
							"attributes":res,
							"attributeType":attrType,
							"attributeId":d.attributeId
						}
					} else {
						return {	
							"key": d.key,
							"location":d.location,
							"categoryId":d.categoryId,
							"attributes":res,
							"attributeType":attrType,
							"attributeId":d.attributeId
						}
					}
				} )
			} )
			.then( function( results ){
				$scope.ruleItems = results;
			} )
			.caught( function( err ) {
				setTimeout( function(){ 
					alert( err.message );
				}, 200 );
			} )
			.finally( function() {
				$scope.update();
				$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
				setTimeout( function(){ $scope.$apply(); } );
			})
		};
		
		$scope.init();
	});
};