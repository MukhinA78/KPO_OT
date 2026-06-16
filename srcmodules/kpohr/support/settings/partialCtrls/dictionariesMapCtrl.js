app.controller( 'DictionariesMapCtrl', function( $scope, $timeout ) {
	var self = this;
	$scope.isInit = false;
	gv_vars.controllerInstances['DictionariesMapCtrl'] = $scope;
	$scope.gv = gv_vars; 
	$scope.existsCategories = gv_vars.existsCategories;
	$scope.dictionariesMapSettings = {};
	$scope.dictionariesMapSettings.mapRows = [];
	$scope.existDictionaries = $scope.gv.existsDictionaries;
	
	$scope.createTest = function() {
		$scope.modalScope.loading( "Waiting..." );
		return Promise.resolve( $.ajax( {
			type: "POST",
			url	: gv_vars.urlPrefix,
			data:{
				"func":"kpohr.createXMLMap"
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert( "", "XML map file successfully created." );
				return true;
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			setTimeout( function() { 
				$scope.modalScope.alert( "Error", err.message, "error" );
			} );
		} )
	};
	
	$scope.saveProcess = function( newObj ) {
		var settingRow, fieldRow, dictData, fieldData,
		dictionaryID = null, isEnabled = false, 
		dictionaryName = "", fieldID = null,
		fieldName = "", keyField = null,
		mapDataForSave = [], dataForSave = {}, i, setting;
		
		$scope.modalScope.loading( "Waiting..." );
		for( i = newObj.mapRows.length - 1; i>=0; i-- ) {
			setting = newObj.mapRows[i];
			if( setting ){
				if( !setting.dictionaryID ) {
					_.remove( newObj.mapRows, { "$$hashKey": setting['$$hashKey'] } );
				}
			}
		}
		for( i = newObj.mapRows.length - 1; i>=0; i-- ) {
			setting = newObj.mapRows[i];
			dictionaryID = setting.dictionaryID;
			keyField = setting.keyField;
			dictionaryName = "";
			isEnabled = setting.isEnabled;
			dictData = _.find( $scope.existDictionaries, { "ID": dictionaryID } );
			if( dictData ) {
				dictionaryName = dictData.Name;
			}
			var saveItem = {
				"isEnabled":isEnabled,
				"dictionaryID":dictionaryID,
				"dictionaryName":dictionaryName,
				"keyField": keyField,
				"fieldID":null,
				"fieldName":""
			}
			var fieldAssign = false;
			for( j = setting.fileldsRows.length - 1; j>=0; j-- ) {
				fieldAssign = true;
				fieldRow = setting.fileldsRows[j];
				fieldID = fieldRow.ID;
				fieldData = _.find( setting.existFields, { "ID": fieldID } );
				if( fieldData ) {
					fieldName = fieldData.DisplayAttrName;
					saveItem.fieldID = fieldID;
					saveItem.fieldName = fieldName;
					mapDataForSave.push(  $.extend( true, {}, saveItem ) );
				}
				fieldID = null;
				fieldName = "";
			}
			if( !fieldAssign ) {
				mapDataForSave.push( $.extend( true, {}, saveItem ) );
			}
			dictionaryID = null;
			isEnabled = false;
			dictionaryName = "";
		};
		dataForSave = {
			"map": mapDataForSave,
			"tags":{
				"rootTag":($scope.rootTag)?$scope.rootTag:"",
				"dictionaryTag":($scope.dictionaryTag)?$scope.dictionaryTag:"",
				"recordTag":($scope.recordTag)?$scope.recordTag:"",
				"columnTag":($scope.columnTag)?$scope.columnTag:""
			}
		}
		return Promise.resolve( $.ajax( {
			type: "POST",
			url	: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.saveDictionariesMapSettings",
				"data" : JSON.stringify( dataForSave )
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				setTimeout( function() {
					$scope.modalScope.alert( "", "Data successfully saved." );
				} );
			} else {
				throw new Error( res.errMsg );
			}
		} )	
		.caught( function( err ) {
			setTimeout( function() { 
				$scope.modalScope.alert( "Error", err.message );
			} );
		} )
		.finally( function() {
			setTimeout( function(){ 
				$scope.$apply();
			} );
		} )
	};
	
	$scope.saveDictMapSettings = function() {
		
		var newObj = $.extend(true, {}, $scope.dictionariesMapSettings );
		var i, setting, requiredFieldsIsNoFill = false;
		for( i = newObj.mapRows.length - 1; i>=0; i-- ) {
			setting = newObj.mapRows[i];
			if( setting ){
				if( !setting.dictionaryID ) {
					requiredFieldsIsNoFill = true;
					break;
				}
			}
		}
		
		if( requiredFieldsIsNoFill ) {
			$scope.modalScope.confirm( "Warning", "The (Dictionary) field is empty, the data associated with this field will not be saved. Proceed?", "quest")
			.then( function( res ) {
				if( res ) {
					$scope.saveProcess( newObj );
				}
			} )
		} else {
			$scope.saveProcess( newObj )
		}
	};
	
	$scope.addDictionary = function() {
		$scope.dictionariesMapSettings.mapRows.push({
			"fileldsRows":[]
		});
		$timeout(function() {
			$scope.$apply();
		});
	};
	
	$scope.delDictionary = function( key ) {
		var row = _.remove( $scope.dictionariesMapSettings.mapRows, { "$$hashKey":key } );
		setTimeout( function(){
			$scope.$apply();
		} );
	};
	
	$scope.addDictionaryField = function( key ) {
		var row = _.find( $scope.dictionariesMapSettings.mapRows, { "$$hashKey": key } );
		if( row ) {
			row.fileldsRows.push( {
				
			} );
			$timeout(function() {
				$scope.$apply();
			});
		}
	};
	
	$scope.getDictionaryFields = function( dictID ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url	: gv_vars.urlPrefix,
			data:{
				"func":"kpodictionaries.GetDictionaryFields",
				"DictID":dictID
			}
		}) )
		.then( function( res ){
			if( res.OK ) {
				return res.attrsStructure;
			} else {
				throw new Error( res.errMsg );
			}
		} )
	};
	
	$scope.changeDictionary = function( key ) {
		var row = _.find( $scope.dictionariesMapSettings.mapRows, { "$$hashKey": key } );
		if( row ) {
			$scope.modalScope.loading( "Waiting..." );
			return $scope.getDictionaryFields( row.dictionaryID )
			.then( function( res ){
				row.existFields = res;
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
	};
	
	$scope.delField = function( rowKey, fileldKey ) {
		var row = _.find( $scope.dictionariesMapSettings.mapRows, { "$$hashKey": rowKey } );
		if( row && row.fileldsRows.length > 1 ) {
			_.remove( row.fileldsRows, { "$$hashKey":fileldKey } );
			setTimeout( function(){ 
				$scope.$apply();
			} );
		}
	};
	
	$scope.getDictionariesMapSettings = function() {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.getDictionariesMapSettings"
			}
		} ) )
		.then( function( res ) {
			if( res.ok ) {
				var maps = res.data;
				return maps;
			} else {
				throw new Error( res.errMsg );
			}
		} )
	};
	
	$scope.init = function() {
		if( !$scope.isInit ) {
			$scope.isInit = true;
			$scope.modalScope.loading( "Waiting..." );
			return $scope.getDictionariesMapSettings()
			.then( function( data ) {
				
				$scope.rootTag = data.tags.rootTag;
				$scope.dictionaryTag = data.tags.dictionaryTag;
				$scope.recordTag = data.tags.recordTag;
				$scope.columnTag = data.tags.columnTag;
				return Promise.map( data.map,  function( row ) {
					return $scope.getDictionaryFields( row.DictID )
					.then( function( res ){
						var obj =  {
							isEnabled: (row.Enabled)?true:false,
							dictionaryID: row.DictID,
							keyField:row.KeyField,
							existFields: res,
							fileldsRows:[]
						};
						var i = 0;
						for( i = 0; i<row.fields.length; i++ ){
							obj.fileldsRows.push( {
								"ID":row.fields[i].FieldID
							} );
						}
						return obj;
					} )
				} )
				.then( function( data ) {
					$scope.dictionariesMapSettings.mapRows = data;
					$scope.modalScope.close();
					setTimeout( function(){ 
						$scope.$apply();
					} );
				} )
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error")
			} )
			.finally( function(){
				
			} )
		}
	};
});