var RuleCtrl = function ($scope, $timeout ) {
	angular.element(document).ready(function () {
		$scope.ruleItems = [];
		$scope.initData = commonData.Rule;
		$scope.ExistsCatData = commonData.ExistsCatData;
		$scope.addItemToRule = function() {
			$scope.ruleItems.push({
				"key": "",
				"isSeqKey":false,
				"location":{
					"bws":false,
					"parent":false,
					"current":true
				},
				"categoryId":null,
				"attributes":[],
				"attributeId":null,
				"attributeType":null,
				"dateFormat":""
			});
		};
		
		$scope.update = function() {
			var buf=[];
			_.forEach( $scope.ruleItems, function( item ) {
				buf.push( {
					"key": item.key,
					"isSeqKey":item.isSeqKey,
					"location": item.location,
					"categoryId": ( typeof( item.categoryId ) === 'String' )? parseInt( item.categoryId, 10 ) : item.categoryId,
					"attributeId": ( typeof( item.attributeId ) === 'String' )? parseInt( item.attributeId, 10 ) : item.attributeId,
					"attributeType": ( typeof( item.attributeType ) === 'String' )? parseInt( item.attributeType, 10 ) : item.attributeType,
					"dictionaryValueField": ( typeof( item.dictionaryValueField ) === 'String' )? parseInt( item.dictionaryValueField, 10 ) : item.dictionaryValueField,
					"dateFormat":item.dateFormat
				});
			});
			_.remove(buf, { "key": "SeqInCat_" + commonData.catID })
			buf.push({
				"isSeqKey": false,
				"key":"SeqInCat_" + commonData.catID,
				"location":{
					"bws":false,
					"parent":false,
					"current":true
				}, 
				"categoryId":commonData.catID,
				"attributeType": 691
			})
			$("#Rule").val( JSON.stringify( buf ) );
			setTimeout( function(){ $scope.$apply(); } );
		};
		$scope.seqKeyChange = function( rowKey ) {
			$scope.update();
		};
		$scope.keyChange = function( rowKey ) {
			$scope.update();
		};
		$scope.dateFormatChange = function (rowKey){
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
			return Promise.resolve( $.ajax( {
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
		$scope.getDictionariFields = function( dictionaryID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: urlPrefix,
				data: {
					"func"		:	"kpodictionaries.GetDictionaryFieldsNA",
					"DictID"	:	dictionaryID
				}
			} ) )
			.then( function( fieldsData ) {
				return fieldsData
			} )
		};
		$scope.changeCategory = function( rowKey, old ) {
			$scope.isError = false;
			var row = _.find( $scope.ruleItems, { "$$hashKey": rowKey } );
			if( row && row.categoryId ) {
				$scope.modalScope.loading( "Waiting...");
				return $scope.getAttrsOfCategory( row.categoryId )
				.then( function( res ) {
					return Promise.map( res, function( item ) {
						if( item['Type'] == 600 ) {
							return $scope.getDictionariFields( item['DictionaryID'] )
							.then( function( fieldsData ) {
								if( fieldsData.OK && fieldsData.attrsStructure.length > 0 ) {
									var fieldsList = [];
									_.forEach( fieldsData.attrsStructure, function( ad ) {
										fieldsList.push( {
											"name":ad.DisplayAttrName,
											"id":ad.InternalAttrName
										} );
										index++;
									} )
									item['dictionaryValueFields'] = fieldsList;
									return item;
								} else {
									return item
								}
							} )
						} else {
							return item
						}
					} )
					.then( function( result ) {
						result =_.sortByAll(result, ['DisplayName']);
						_.forEach( result, function( r ) {
							if( r.Type == 600 ){
								if( !row.dictionaryValueFields ){
									row.dictionaryValueFields = {};
								};
								row.dictionaryValueFields[r.ID] = r.dictionaryValueFields;
							}
						} )
						row.attributes = result;
						row.attributeId = null;
						row.attributeType = null;
						row.dictionaryValueField = null;
						$scope.update();
					} )
				} )
				.caught( function( err ) {
					$scope.isError = true
					$scope.modalScope.alert( "Error", err.message, "error");
				} )
				.finally( function() {
					setTimeout( function(){ 
						$scope.$apply(); 
						if( !$scope.isError ) {
							$scope.modalScope.close();
						}
					} );
				} )
			}
		};
		$scope.changeDictionaryVField = function( rowKey, value ) {
			var row = _.find( $scope.ruleItems, { "$$hashKey": rowKey } );
			if( row ) {
				var check = _.find( $scope.ruleItems, function(o) { 
					return ( 
						o.categoryId == row.categoryId && 
						o.attributeId == row.attributeId && 
						o.location.bws == row.location.bws &&
						o.location.parent == row.location.parent &&
						o.location.current == row.location.current &&
						o.dictionaryValueField == row.dictionaryValueField &&
						o.$$hashKey != rowKey
					); 
				} );
				if( check ) {
					row.dictionaryValueField = null;
					setTimeout( function(){ 
						$scope.modalScope.alert( "Error", commonData.attributeIsExist, "error");
					}, 200 );
				} else {
					row.dictionaryValueField = value;
				}
				$scope.update();
			}
		};
		
		$scope.changeAttribute = function( rowKey, old ) {
			var row = _.find( $scope.ruleItems, { "$$hashKey": rowKey } );
			if( row ) {
				var attr = _.find ( row['attributes'], {"ID": parseInt( row.attributeId ) } );
				var check;
				if( attr.Type != 600 ) {
					check = _.find( $scope.ruleItems, function(o) { 
						return ( 
							o.categoryId == row.categoryId && 
							o.attributeId == row.attributeId && 
							o.location.bws == row.location.bws &&
							o.location.parent == row.location.parent &&
							o.location.current == row.location.current &&
							o.$$hashKey != rowKey 
						); 
					} );
				} else {
					check = false;
				}
				if( check ) {
					row.attributeType = attr.Type;
					row.attributeId = ( old || old == 0 ) ? old : null;
					setTimeout( function(){ 
						$scope.modalScope.alert( "Error", commonData.attributeIsExist, "error");
					}, 200 );
				} else {
					row.oldAttributeId = row.attributeId;
					row.attributeType = attr.Type;
					row.dictionaryValueField = null;
				}
				$scope.update();
			}
		};
		
		$scope.deleteItemToRule = function( rowKey ) {
			_.remove( $scope.ruleItems, { "$$hashKey": rowKey } );
			$scope.update();
			setTimeout( function(){ $scope.$apply(); } );
		};
		
		$scope.init = function() {
			$scope.isError = false;
			$scope.modalScope.loading( "Waiting...");
			// Passing by settings array
			return Promise.map( $scope.initData, function( d ) {
				return $scope.getAttrsOfCategory( d.categoryId )
				.then( function( res ){
					return {	
						"isSeqKey": d.isSeqKey,
						"key": d.key,
						"location":d.location,
						"categoryId":d.categoryId,
						"attributes":res,
						"attributeType":d.attributeType,
						"attributeId":d.attributeId,
						"dictionaryValueField" : d.dictionaryValueField,
						"dictionaryValueFields" : {},
						"dateFormat":d.dateFormat
						
					}
				} )
			} )
			.then( function( res ){
				return Promise.map( res, function( item ) {
					return Promise.map( item.attributes, function( attr ) {
						if( attr['Type'] == 600 ) {	
							return $scope.getDictionariFields( attr['DictionaryID'] )
							.then( function( fieldsData ) {
								if( fieldsData.OK && fieldsData.attrsStructure.length > 0 ) {
									var fieldsList = [];
									_.forEach( fieldsData.attrsStructure, function( ad ) {
										fieldsList.push( {
											"name": ad.DisplayAttrName,
											"id": ad.InternalAttrName
										} );
									} )
									item['dictionaryValueFields'][attr.ID] = fieldsList;
									return attr; 
								} else {
									return attr
								}
							} )
						} else {
							return attr
						}
					} )
					.then( function( attributes ) {
						item.attributes = attributes
						return item
					} )
				} )
				.then( function( data ) {
					$scope.ruleItems = data;
					$scope.update();
				} )
			} )
			.caught( function( err ) {
				$scope.isError = true;
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				if( !$scope.isError ) {
					$scope.modalScope.close();
				}
				setTimeout( function(){ $scope.$apply(); } );
			} )
		};
		
		$timeout(function() {
			$scope.init();
		});
		
		$(document).on('change', '#RenameDocumentClassification', function ( e ) {
			
			var v = $('#RenameDocumentClassification').val(),
				v1 = $('#NoRenameDocumentClassification').val(); 
			if( v && v == v1 && v !== '...' ){
				$('#RenameDocumentClassification').val( null );
				$scope.modalScope.alert( "Error", commonData.classificationAlreadyAssigned, "error");
			}
		} );
		$(document).on('change', '#NoRenameDocumentClassification', function ( e ) {
			var v = $('#RenameDocumentClassification').val(),
				v1 = $('#NoRenameDocumentClassification').val();	
			if( v1 && v == v1 && v1 !== '...' ){
				$('#NoRenameDocumentClassification').val( null );
				$scope.modalScope.alert( "Error", commonData.classificationAlreadyAssigned, "error");
			}
		} );
	});
};