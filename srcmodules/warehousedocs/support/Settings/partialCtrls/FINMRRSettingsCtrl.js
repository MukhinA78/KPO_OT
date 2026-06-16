app.controller( 'FINMRRSettingsCtrl', function( $scope, $timeout ) {
	gvars.controllerInstances['FINMRRSettingsCtrl'] = $scope;
	app.controllers['FINMRRSettingsCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gvars.tr,
		gv : gvars,
		existsCategories : gvars.existsCategories,
		existsDictionaries : gvars.existsDictionaries,
		existsInvoiceTypes : gvars.existsInvoiceTypes,
		existsClassifications: gvars.existsClassifications,
		settings : { mapRows:[] },
		wPopUpWindow : null,
		selectGroup : function( key, inArray, varName ) {
			return app.controllers.mainCtrl.selectGroup( key, inArray, varName, $scope )
		},
		
		selectOtObject : function( pref, subtype, key, description ) {
			return app.controllers.mainCtrl.selectOtObject( pref, subtype, key, description, $scope );
		},
		
		getCategoryAttr : function( catID ){
			return app.controllers.mainCtrl.getCategoryAttr( catID );
		},
		
		prepareData: function( obj ) {
			obj.MRRGroupID = ( obj.MRRGroupID ) ? parseInt( obj.MRRGroupID ) : 0;
			obj.MRRGroupName = ( obj.MRRGroupName ) ? obj.MRRGroupName : '';
			obj.FinanceMRRCategoryID = ( obj.FinanceMRRCategoryID ) ? parseInt( obj.FinanceMRRCategoryID ) : 0;
			obj.FinanceMRRCategoryID_Buffer = ( obj.FinanceMRRCategoryID_Buffer ) ? parseInt( obj.FinanceMRRCategoryID_Buffer ) : 0;
			obj.FinanceMRRCategoryID_OLD = ( obj.FinanceMRRCategoryID_OLD ) ? parseInt( obj.FinanceMRRCategoryID_OLD ) : 0;
			obj.FinanceMRRClassificationsID = ( obj.FinanceMRRClassificationsID ) ? parseInt( obj.FinanceMRRClassificationsID ) : 0;
			obj.MRRCompoundID = ( obj.MRRCompoundID ) ? parseInt( obj.MRRCompoundID ) : 0;
			obj.MRRCompoundName = ( obj.MRRCompoundName ) ? obj.MRRCompoundName :'';
			obj.MRRMapID = ( obj.MRRMapID ) ? parseInt( obj.MRRMapID ) : 0;
			obj.MRRMapName = ( obj.MRRMapName ) ? obj.MRRMapName : '';
			obj.MRRCompTmpID = ( obj.MRRCompTmpID ) ? parseInt( obj.MRRCompTmpID ) : 0;
			obj.MRRCompTmpName = ( obj.MRRCompTmpName ) ? obj.MRRCompTmpName : '';
			obj.MRRCompTmpDirID = ( obj.MRRCompTmpDirID ) ? parseInt( obj.MRRCompTmpDirID ) : 0;
			obj.MRRCompTmpDirName = ( obj.MRRCompTmpDirName ) ? obj.MRRCompTmpDirName : '';
			obj.MRRTypeAttrID = ( obj.MRRTypeAttrID ) ? obj.MRRTypeAttrID : null;
			obj.MRRTypeAttrID_OLD = ( obj.MRRTypeAttrID_OLD ) ? obj.MRRTypeAttrID_OLD : null;
			obj.AttrWarehouseID = ( obj.AttrWarehouseID ) ? obj.AttrWarehouseID : null;
			obj.AttrWarehouseID_OLD = ( obj.AttrWarehouseID_OLD ) ? obj.AttrWarehouseID_OLD : null;
			obj.DocTypeID = ( obj.DocTypeID ) ? obj.DocTypeID : null;
			obj.SequenceNumberAttributeID = ( obj.SequenceNumberAttributeID ) ? obj.SequenceNumberAttributeID : null;
			return obj
		},
		saveMRR : function(){
			if( $scope.settings ) {
				var item,i;
				var newObj = $.extend( true, {}, $scope.settings );
				
				newObj = $scope.prepareData( newObj );
				$scope.modalScope.loading( "Please, wait." );
				
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gvars.url,
					data: {
						"func"	:	"warhouseadmin.saveMRR",
						"data"	:	JSON.stringify( newObj )
					}
				} ) )
				.then( function( res ){
					if( res.ok ) {
						$scope.modalScope.alert( "Message", $scope.gv.tr.successfullySaved, "message");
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
		},
		
		addAttrMapRow : function() {
			$scope.settings.mapRows.push( {
					"TagName":"",
					"ValueTagName":"",
					"DictID":null,
					"DictFieldID":null
				}
			);
			setTimeout( function(){
				$scope.$apply();
			} );
		},
		
		delAttrMapRow : function( key ) {
			var row = _.remove( $scope.settings.mapRows, { "$$hashKey":key } );
			setTimeout( function(){ 
				$scope.$apply();
			} );
		},
		
		changeFinInvCategory : function() {
			$scope.modalScope.loading( "Please, wait." );
			return $scope.getCategoryAttr( $scope.settings.FinanceMRRCategoryID )
			.then( function( res ){
				$scope.WMCommonProfile = res;
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				setTimeout( function() { $scope.$apply(); } );
			} )
		},
		
		getDictionaryFields : function( dictID ) {
			return app.controllers.mainCtrl.getDictionaryFields( dictID );
		},
		
		changeAttribute : function( rowkey ) {
			var row;
			if( rowkey ) {
				row = _.find( $scope.settings.mapRows, { "$$hashKey": rowkey } );
			}
			if( row ) {
				row.AttrType = 0;
				for( attr of $scope.WMCommonProfile ) {
					if( attr.ID == row.AttrID ) {
						row.AttrType = attr.Type;
						break;
					}
				}
			}
		},
		
		changeDictionary : function( dictID, key, rowkey ) {
			var row;
			if( rowkey ) {
				row = _.find( $scope.settings.mapRows, { "$$hashKey": rowkey } );
			}
			if( row ) {
				$scope.modalScope.loading( "Please, wait." );
				var rowDictID = row.DictID;
				return $scope.getDictionaryFields( rowDictID )
				.then( function( res ) {
					row.DictFieldsData = res;
					$scope.modalScope.close();
				} )
				.caught( function( err ) {
					setTimeout( function() { 
						$scope.modalScope.alert( "Error", err.message );
					} );
				} )
			} else {
				$scope.modalScope.loading( "Please, wait." );
				return $scope.getDictionaryFields( dictID )
				.then( function( res ){
					$scope[ key ] = res;
					$timeout(function() {
						$scope.$apply();
					});
					$scope.modalScope.close();
				} )	
				.caught( function( err ) {
					setTimeout( function() { 
						$scope.modalScope.alert( "Error", err.message );
					} );
				} )
			}
		},
		
		init : function() {
			if( !$scope.isInit ) {
				$scope.isInit = true;
				$scope.initData();
			}
		},
		initData : function() {
			$scope.settings = gvars.settingsMRR;
			
			if( !$scope.settings.mapRows ){
				$scope.settings.mapRows = [];
			}
									
			if( Object.keys( $scope.settings ).length == 0 ){
				return true;
			}
			
			$scope.settings = $scope.prepareData( $scope.settings );
			
			$scope.modalScope.loading( "Please, wait." );
			return Promise.all( [	
				$scope.getCategoryAttr( $scope.settings.FinanceMRRCategoryID ), 
				$scope.getCategoryAttr( $scope.settings.FinanceMRRCategoryID_OLD )
				] )
			.spread( function( cats, catsOld ){
				$scope.WMCommonProfile = cats;
				$scope.WMCommonProfile_OLD = catsOld;
								
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				setTimeout( function() { $scope.$apply(); } );
			} )
		}
	}
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody);
			$scope.init();
		}
	}, 10 );
} )