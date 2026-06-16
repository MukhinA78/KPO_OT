app.controller( 'attrsEmployeeMapCtrl', function( $scope, $timeout ) {
	var self = this;
	$scope.isInit = false;
	gv_vars.controllerInstances['attrsEmployeeMapCtrl'] = $scope;
	$scope.gv = gv_vars; 
	$scope.existsCategories = gv_vars.existsCategories;
	$scope.existsCSObjectTypes = gv_vars.existsCSObjectTypes;
	$scope.existDictionaries = $scope.gv.existsDictionaries;
	$scope.attributesMapSettings = {};
	$scope.attributesMapSettings.mapRows = [];
	
	$scope.browseFolder = function( foldername ) {
		var windowWidth = 800,
			windowHeight = 600,
			dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
			dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
			screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
			screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
			leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2 ) ) + dualScreenLeft,
			toppos = ( ( screenheight / 2 ) - ( windowHeight / 2 ) ) + dualScreenTop;
		$scope.wPopUpWindow = window.open($scope.gv.urlPrefix + "?func=ll&objAction=targetBrowse" +
				"&headerLabel=" + $scope.gv.tr.SelectFolder +
				"&formname=configEmployeeAttrsMapForm" +
				"&fieldprefix=" + foldername +
				"&selectScreen={0}" , //node subtypes, folders only
				"SelectWidget",
				'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
		if ( !$scope.eventInterval ) {
			$scope.eventInterval = window.setInterval( function() {
				try {
					if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow .closed ) {
						window.clearInterval( $scope.eventInterval );
						
						$scope[foldername+'_ID'] = (configEmployeeAttrsMapForm[ foldername + '_ID' ])?configEmployeeAttrsMapForm[ foldername + '_ID' ].value:null;
						$scope[foldername+'_PathSaved'] = (configEmployeeAttrsMapForm[ foldername + '_Path' ])?configEmployeeAttrsMapForm[ foldername + '_Path' ].value:null;
						
						$scope.eventInterval = null;
						$scope.wPopUpWindow = null;
					}
				}
				catch (e) {
				}
			}, 300);
		}
		if ( $scope.wPopUpWindow.focus )
		{
			$scope.wPopUpWindow.focus();
		}
	};
	
	$scope.changeMainDictionary = function( key ) {
		var row = _.find( $scope.attributesMapSettings.mapRows, { "$$hashKey": key } );
		if( row ) {
			var i, dictID = row.DictID;
			var MDFlagValue = row.disableMDFlag;
			for( i = 0; i<$scope.attributesMapSettings.mapRows.length; i++ ){
				if( $scope.attributesMapSettings.mapRows[i].DictID ){
					if ( $scope.attributesMapSettings.mapRows[i].DictID == dictID ) {
						$scope.attributesMapSettings.mapRows[i].IsMainDict = !MDFlagValue;
					} else {
						$scope.attributesMapSettings.mapRows[i].IsMainDict = !!MDFlagValue;
					}
				}
			}
		}
	};
	
	$scope.changeFullNameDictionary = function() {
		
		if( $scope.FullNameDictionatyID ) {
			$scope.modalScope.loading( "Waiting..." );
			return $scope.getDictionaryFields( $scope.FullNameDictionatyID )
			.then( function( res ){
				$scope.FullNameDictFieldsData = res;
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
		} else {
			$scope.FullNameDictFieldsData = [];
		}
	};
	
	$scope.changeDictionary = function( key ) {
		var row = _.find( $scope.attributesMapSettings.mapRows, { "$$hashKey": key } );
		if( row ) {
			
			if( row.DictID ) {
				$scope.modalScope.loading( "Waiting..." );
				return $scope.getDictionaryFields( row.DictID )
				.then( function( res ){
					row.dictFieldsData = res;
					row.disableMDFlag = false;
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
			} else {
				row.dictFieldsData = [];
				row.disableMDFlag = false;
			}
		}
	};
	
	$scope.DocumentTypeCategoryChange = function() {
		if( $scope.DocumentTypeCategoryID ){
			$scope.modalScope.loading( "Waiting..." );
			return $scope.getCategoryAttr( $scope.DocumentTypeCategoryID )
			.then( function( res ){
				if( res.OK ){
					$scope.attrsOfEmpployeesCategory = res.value;
					$scope.DocumentTypeAttributeID = null;
					$scope.modalScope.close();
					setTimeout( function() { $scope.$apply(); } );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert("Error", err.message, "error");
			} )
		}
	};
	
	$scope.changeCategory = function( key ) {
		
		var row = _.find( $scope.attributesMapSettings.mapRows, { "$$hashKey": key } );
		if( row ) {
			$scope.modalScope.loading( "Waiting..." );
			return $scope.getCategoryAttr( row.CategoryID )
			.then( function( res ){
				if( res.OK ){
					row.attrsData = res.value;
					row.AttrID = null;
					$scope.modalScope.close();
					setTimeout( function() { $scope.$apply(); } );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert("Error", err.message, "error");
			} )
		}
	};
	
	$scope.changeAttribute = function( key ) {
		
		var attrType, row = _.find( $scope.attributesMapSettings.mapRows, { "$$hashKey": key } );
		if( row ) {
			var attr = _.find( row.attrsData, { "ID": row.AttrID } );
			if( attr ) {
				attrType = attr.Type;
				row.attrType = attrType;
				setTimeout( function() { $scope.$apply(); } );
			}
		}
	};
	
	$scope.getCategoryAttr = function( catID ){
		if( catID ) {
			return Promise.resolve( $.ajax( {
				type: "GET",				
				url: gv_vars.urlPrefix + "/api/v1/kpointegration/GetAttrsOfCategories/" + catID,
				headers: {
					OTCSticket: decodeURIComponent( $.cookie('LLCookie'))
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					return res.data;
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				throw new Error( ( err.message ) ? err.message:err.responseJSON.error );
			} )
		} else {
			return Promise.resolve({"value":[]});
		}
	};
	
	$scope.saveAttrsMapSettings = function() {
		$scope.modalScope.loading( "Waiting..." );
		var newObj = $.extend(true, {}, $scope.attributesMapSettings );
		var setting;
		for( i = newObj.mapRows.length - 1; i>=0; i-- ) {
			setting = newObj.mapRows[i];
			if( setting ){
				if( !setting['TagName'] && !setting['CategoryID'] && !setting['AttrID']) {
					_.remove( newObj.mapRows, { "$$hashKey": setting['$$hashKey'] } );
				} else {
					newObj.mapRows[i] = _.omit( newObj.mapRows[i], '$$hashKey' );
					newObj.mapRows[i] = _.omit( newObj.mapRows[i], 'attrsData' );
					newObj.mapRows[i] = _.omit( newObj.mapRows[i], 'dictFieldsData' );
				}
			};
		};
		var dataToSave = {
			"rootTag": ($scope.RootTagName)?$scope.RootTagName:"",
			"rootFolder_PathSaved": ($scope.rootFolder_PathSaved)?$scope.rootFolder_PathSaved:"",
			"rootFolder_ID": ($scope.rootFolder_ID)?$scope.rootFolder_ID:null,
			"csObjectType": ($scope.CSObjectType) ? $scope.CSObjectType : null,
			"fullNameDictionatyID": ($scope.FullNameDictionatyID) ? $scope.FullNameDictionatyID : null,
			"fullNameDictionatyFieldID": ($scope.FullNameDictionatyFieldID) ? $scope.FullNameDictionatyFieldID : null,
			"CVRecordID": ($scope.CVRecordID) ? $scope.CVRecordID : null,
			"DocumentTypeCategoryID": ($scope.DocumentTypeCategoryID) ? $scope.DocumentTypeCategoryID : null,
			"DocumentTypeAttributeID": ($scope.DocumentTypeAttributeID) ? $scope.DocumentTypeAttributeID : null,
			"map": ( newObj )? newObj : []
		}
		return Promise.resolve( $.ajax({
			type: "POST",				
			url	: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.saveEmployeeAttrsMapSettings",
				"data" : JSON.stringify( dataToSave )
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
	
	$scope.addAttrMapRow = function() {
		$scope.attributesMapSettings.mapRows.push(
			{
				"TagName":"",
				"IsUniqueKey":false,
				"ValueTagName":"",
				"DictID":null,
				"DictFieldID":null
			}
		);
		setTimeout( function(){ 
			$scope.$apply();
		} );
	};
	
	$scope.delAttrMapRow = function( key ) {
		var row = _.remove( $scope.attributesMapSettings.mapRows, { "$$hashKey":key } );
		setTimeout( function(){ 
			$scope.$apply();
		} );
	};

	$scope.getDictionaryFields = function( dictId ) {
		if( dictId ) {
			return Promise.resolve( $.ajax( {
				type: "GET",
				url: gv_vars.urlPrefix + "/api/v1/kponotificationsrules/GetDictionaryFields/" + dictId,
				headers: {
					OTCSticket: decodeURIComponent( $.cookie('LLCookie'))
				}
			} ) )
			.then( function( res ){
				if( res.ok ){
					return res.data.value
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				throw new Error( (err.message)?err.message:err.responseJSON.error );
			} )
		} else {
			return Promise.resolve([]);
		}
	};
	
	$scope.getAttrsMapSettings = function() {
		return Promise.resolve( $.ajax( {
			type: "POST",				
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.getEmployeeAttrsMapSettings"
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
	
	$scope.parsingTest = function() {
		$scope.modalScope.loading( "Waiting..." );
		return Promise.resolve( $.ajax( {
			type: "POST",				
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.parsingTest"
			}
		} ) )
		.then( function( res ) {
			if( res.ok ) {
				$scope.modalScope.alert( "", "Test successfully complited." );
				return true;
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert("Error", err.message, "error");
		} )
	};
	
	$scope.init = function() {
		if( !$scope.isInit ) {
			$scope.isInit = true;
			$scope.modalScope.loading( "Waiting..." );
			var attrType = null;
			return $scope.getAttrsMapSettings()
			.then( function( data ) {
				$scope.RootTagName = data.rootTag;
				$scope.CSObjectType = data.csObjectType;
				$scope.rootFolder_PathSaved = data.rootFolder_PathSaved;
				$scope.rootFolder_ID = data.rootFolder_ID;
				$scope.FullNameDictionatyID = data.fullNameDictionatyID;
				$scope.FullNameDictionatyFieldID = data.fullNameDictionatyFieldID;
				$scope.CVRecordID = data.CVRecordID;
				$scope.DocumentTypeCategoryID = data.DocumentTypeCategoryID;
				$scope.DocumentTypeAttributeID = data.DocumentTypeAttributeID;
				return $scope.getCategoryAttr( $scope.DocumentTypeCategoryID )
				.then( function( res2 ) {
					$scope.attrsOfEmpployeesCategory =  res2.value;
					return $scope.getDictionaryFields( $scope.FullNameDictionatyID )
					.then( function( res1 ){
						$scope.FullNameDictFieldsData = res1;
					} )
				} )
				.finally( function(){
					return Promise.map( data.map,  function( row ) {
						return $scope.getCategoryAttr( row.CatID )
						.then( function( res ) {
							var attr = _.find( res.value, { "ID": row.AttrID } );
							res.initAttrType = null;
							if( attr ) {
								res.initAttrType = attr.Type;
							}
							if( row.DictID ) {
									return $scope.getDictionaryFields( row.DictID )
									.then( function( res_d ) {
										$scope.attributesMapSettings.mapRows.push(
											{
												"TagName":row.XMLTag,
												"IsUniqueKey":!!(row.IsKey),
												"ValueTagName":row.XMLValueTag,
												"CategoryID":row.CatID,
												"AttrID":row.AttrID,
												"attrsData": res.value,
												"DictID":row.DictID,
												"IsMainDict":!!(row.IsMainDict),
												"DictFieldID":row.DictFieldID,
												"dictFieldsData": res_d,
												"disableMDFlag":false,
												"attrType":res.initAttrType
											}
										);
									} )
									return true
							} else {
								$scope.attributesMapSettings.mapRows.push(
									{
										"TagName":row.XMLTag,
										"IsUniqueKey":!!(row.IsKey),
										"ValueTagName":row.XMLValueTag,
										"CategoryID":row.CatID,
										"AttrID":row.AttrID,
										"attrsData": res.value,
										"DictID":null,
										"IsMainDict":false,
										"DictFieldID":null,
										"dictFieldsData": [],
										"disableMDFlag":true,
										"attrType":res.initAttrType
									}
								);
								return true;
							}
						} )
					} )
					.then( function(){
						$scope.modalScope.close();
						return true;
					} )
				} )
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error") 
			} )
			.finally( function(){
				setTimeout( function(){ 
					$scope.$apply();
				} );
			} )
		}
	};
	
});