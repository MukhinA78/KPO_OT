app.controller( 'OldDataMigrateCtrl', function( $scope, $timeout ) {
	var self = this;
	$scope.isInit = false;
	gv_vars.controllerInstances['OldDataMigrateCtrl'] = $scope;
	$scope.gv = gv_vars; 
	$scope.existsCategories = gv_vars.existsCategories;
	$scope.existsCSObjectTypes = gv_vars.existsCSObjectTypes;
	$scope.existDictionaries = $scope.gv.existsDictionaries;
	$scope.existsClassifications = gv_vars.existsClassifications;
	$scope.settings = {
		srcCategoryID : null,
		dstCategoryID : null,
		attrsMap:[]
	};
	$scope.readyCount = 0;
	
	$scope.browseFolder = function( foldername, selectableType ) {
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
				"&formname=DataMigrateForm" + 
				"&fieldprefix=" + foldername + 
				"&selectScreen={" + selectableType + "}" , //node subtypes, folders only
				"SelectWidget",
				'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
		if ( !$scope.eventInterval ) {
			$scope.eventInterval = window.setInterval( function() {
				try {
					if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow .closed ) {
						window.clearInterval( $scope.eventInterval );
						
						$scope.settings[foldername+'_ID'] = (DataMigrateForm[ foldername + '_ID' ])?DataMigrateForm[ foldername + '_ID' ].value:null;
						$scope.settings[foldername+'_PathSaved'] = (DataMigrateForm[ foldername + '_Path' ])?DataMigrateForm[ foldername + '_Path' ].value:null;
					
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
	
	$scope.changeCategory = function( direct ) {
		var catID;
		if( direct == 'src' ) {
			catID = $scope.settings.srcCategoryID;
			$scope.modalScope.loading( "Waiting..." );
			return $scope.getCategoryAttr( catID )
			.then( function( res ){
				if( res.OK ){
					$scope.srcAttrsData = res.value;
					$scope.modalScope.close();
					setTimeout( function() { $scope.$apply(); } );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert("Error", err.message, "error");
			} )
		}
		if( direct == 'dst' ) {
			catID = $scope.settings.dstCategoryID;
			$scope.modalScope.loading( "Waiting..." );
			return $scope.getCategoryAttr( catID )
			.then( function( res ){
				if( res.OK ){
					$scope.dstAttrsData = res.value;
					$scope.modalScope.close();
					setTimeout( function() { $scope.$apply(); } );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert("Error", err.message, "error");
			} )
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
	
	$scope.addAttrRow = function() {
		$scope.settings.attrsMap.push({
			"srcAttrID":null,
			"dstAttrID":null,
			"dstAttrType":null,
			"srcAttrType":null,
			"srcDictId":null,
			"dstDictId":null,
		});
		setTimeout( function() { $scope.$apply(); } );
	};
	
	$scope.changeKeyPersonAttr = function( key, direct ) {
		var attrID = $scope.settings.srcKeyPersonAttrID;
		var attr = _.find( $scope.srcAttrsData, { "ID": attrID } );
		if( attr.Type != 600 ) {
			$scope.modalScope.alert( "Error", "Attribute of incorrect type has been selected." );
			return
		}
		return $scope.getDictionaryFields( attr.DictionaryID )
		.then( function( res ){
			$scope.srcKeyPersonAttrFieldsData = res;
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
	};
	
	$scope.changeAttribute = function( key, direct ) {
		
		var attr, attrType, row = _.find( $scope.settings.attrsMap, { "$$hashKey": key } );
		if( row ) {
			if( direct == 'src' ) {
				attr = _.find( $scope.srcAttrsData, { "ID": row.srcAttrID } );
				row.srcAttrType = attr.Type;
			}
			if( direct == 'dst' ) {
				attr = _.find( $scope.dstAttrsData, { "ID": row.dstAttrID } );
				row.dstAttrType = attr.Type;
			}
			if( direct == 'src' && attr.Type == 620 ) {
				row.srcDictId = attr.DictionaryID;
			}
			if( direct == 'dst' && attr.Type == 620 ) {
				row.dstDictId = attr.DictionaryID;
			}
			if( direct == 'src' && attr.Type == 600 ) {
				row.srcDictId = attr.DictionaryID;
				$scope.modalScope.loading( "Waiting..." );
				return $scope.getDictionaryFields( row.srcDictId )
				.then( function( res ){
					row.srcDictFieldsData = res;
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
			if( direct == 'dst' && attr.Type == 600 ) {
				row.dstDictId = attr.DictionaryID;
				$scope.modalScope.loading( "Waiting..." );
				return $scope.getDictionaryFields( row.dstDictId )
				.then( function( res ){
					row.dstDictFieldsData = res;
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
			setTimeout( function() { $scope.$apply(); } );
		}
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
			return false
		}
	};
	
	$scope.saveOldMigrateSettings = function() {
		
		$scope.modalScope.loading( "Waiting..." );
		var newObj = $.extend( true, {}, $scope.settings );
		
		for( i = newObj.attrsMap.length - 1; i>=0; i-- ) {
			if( newObj.attrsMap[i] ){
				newObj.attrsMap[i] = _.omit( newObj.attrsMap[i], '$$hashKey' );
				newObj.attrsMap[i] = _.omit( newObj.attrsMap[i], 'srcDictFieldsData' );
				newObj.attrsMap[i] = _.omit( newObj.attrsMap[i], 'dstDictFieldsData' );
			};
		};
		
		var dataToSave = ( newObj )? newObj : {};
		return Promise.resolve( $.ajax({
			type: "POST",
			url	: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.saveOldDataMigrateSettings",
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
	
	$scope.getSettings = function() {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.getOldDataMigrateSettings"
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
		if( $scope.isInit ) {
			return
		}
		$scope.isInit = true;
		$scope.modalScope.loading( "Waiting..." );
		var attrType = null;
		return $scope.getSettings()
		.then( function( data ) {
			if( !data ){
				$scope.modalScope.close();
				return false;
			}
			$scope.settings = {
				srcCategoryID : data.srcCategoryID,
				dstCategoryID : data.dstCategoryID,
				srcFolder_ID : data.srcFolder_ID,
				srcFolder_PathSaved : data.srcFolder_PathSaved,
				dstFolder_ID : data.dstFolder_ID,
				dstFolder_PathSaved : data.dstFolder_PathSaved,
				attrsMap : data.attrsMap,
				dstEmployeeNumberAttrID : data.dstEmployeeNumberAttrID,
				dstFirstNameAttrID : data.dstFirstNameAttrID,
				dstLastNameAttrID : data.dstLastNameAttrID,
				dstPatronymicAttrID : data.dstPatronymicAttrID,
				dstTemplateWS_ID : data.dstTemplateWS_ID,
				dstTemplateWS_PathSaved : data.dstTemplateWS_PathSaved,
				srcKeyPersonAttrID : data.srcKeyPersonAttrID,
				srcKeyPersonFullNameID : data.srcKeyPersonFullNameID,
				EmployeeClassifID: data.EmployeeClassifID
				
			};
			
			return Promise.all( 
				[	$scope.getCategoryAttr( data.srcCategoryID ), 
					$scope.getCategoryAttr( data.dstCategoryID )
				] )
			.spread( function( srcAttrs, dstAttrs, personAttrFilelds ) {
				
				$scope.dstAttrsData = dstAttrs.value;
				$scope.srcAttrsData = srcAttrs.value;
				
				var personAttr = _.find( $scope.srcAttrsData, { "ID": $scope.settings.srcKeyPersonAttrID } );
				var personAttrID = ( personAttr.DictionaryID ) ? personAttr.DictionaryID : 0;
				return $scope.getDictionaryFields( personAttrID )
				.then( function( res ) {
					$scope.srcKeyPersonAttrFieldsData = res;
					return true
				} )
				.finally( function(){
					
					return Promise.map( $scope.settings.attrsMap,  function( row ) {
						var srcAttrId = row.srcAttrID;
						var dstAttrId = row.dstAttrID;
						var srcAttr = _.find( $scope.srcAttrsData, { "ID": srcAttrId } );
						var dstAttr = _.find( $scope.dstAttrsData, { "ID": dstAttrId } );
						if( ( srcAttr && srcAttr.Type == 600 ) && ( !dstAttr || dstAttr.Type != 600 ) ){
							return $scope.getDictionaryFields( srcAttr.DictionaryID )
							.then( function( res ) {
								row.srcDictFieldsData = res;
								return true
							} )	
						} else if( ( srcAttr && srcAttr.Type == 600 ) && ( dstAttr || dstAttr.Type == 600 ) ){
							return Promise.all(
								[	$scope.getDictionaryFields( srcAttr.DictionaryID ), 
									$scope.getDictionaryFields( dstAttr.DictionaryID )
								] )
							.spread( function( srcRes, dstRes ) {
								row.srcDictFieldsData = srcRes;
								row.dstDictFieldsData = dstRes;
								return true
							} )
						} else {
							return true
						}
					} )
					.then( function(){
						return true;
					} )
				} )
			} )
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error") 
		} )
		.finally( function() {
			setTimeout( function() { 
				$scope.$apply();
				$scope.modalScope.close();
			} );
		} )
		
	};
	
	$scope.delAttrRow = function( key ) {
		var row = _.remove( $scope.settings.attrsMap, { "$$hashKey":key } );
		setTimeout( function(){ 
			$scope.$apply();
		} );
	};
	
	$scope.create500WS = function() {
		return $scope.modalScope.confirm( "Warning", "Do you want create 10 WS for test?", "confirm")
		.then( function( res ) {
			if( res ) {
				$scope.modalScope.loading( "Waiting..." );
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv_vars.urlPrefix,
					data: {
						"func"	:	"kpohr.create500TestWS"
					}
				} ) )
				.then( function( res ){
					if( res.ok ) {
						$scope.modalScope.alert( "Message", "10 WS successfully created.", "message");
					} else {
						throw new Error( res.errMsg );
					}
				} )
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error");
				} )
			}
		} )
	};
	
	$scope.clearHistory = function() {
		return $scope.modalScope.confirm( "Warning", "Do you want delete historycal data?", "confirm")
		.then( function( res ) {
			if( res ) {
				$scope.modalScope.loading( "Waiting..." );
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv_vars.urlPrefix,
					data: {
						"func"	:	"kpohr.clearHRMigrateHistory"
					}
				} ) )
				.then( function( res ){
					if( res.ok ) {
						$scope.modalScope.alert( "Message", "History has been removed.", "message");
					} else {
						throw new Error( res.errMsg );
					}
				} )
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error");
				} )
			}
		} )
	};
	
	$scope.saveCurrentState = function() {
		$scope.modalScope.loading( "Waiting..." );
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.saveCurrentHRState"
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert( "Message", "Current state has been successfully saved.", "message");
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
	};
	
	$scope.updateDifBindersCell = function( data, iter ) {
		var strData = JSON.stringify( data[ iter ] );
		return Promise.resolve( $.ajax({
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.wsMergeBindersDifferenceProcess",
				'data'	:	strData
			}
		} ) )
		.then( function( res ) {
			if( res.ok ) {
				$scope.readyCount += data[ iter ].length;
				$scope.modalScope.loading( "Fixed " + $scope.readyCount.toString() + " of " + $scope.bindersCount.toString() + " Binders" );
				setTimeout(function(){ $scope.$apply(); });
				iter += 1;
				if( iter < data.length ) {
					return $scope.updateDifBindersCell( data, iter );
				} else {
					return { "ok":true };
				}
			} else {
				if( res.errMsg ) {
					throw new Error( res.errMsg );
				}
			}
		} )
	};
	
	$scope.updateMapCell = function( data, iter ) {
		var strData = JSON.stringify( data[ iter ] );
		strData = strData.replace(/\[/g, '{');
		strData = strData.replace(/]/g, '}');
		return Promise.resolve( $.ajax({
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.wsMergeBindersProcess",
				'data'	:	strData
			}
		} ) )
		.then( function( res ) {
			if( res.ok ) {
				$scope.readyCount += data[ iter ].length;
				$scope.modalScope.loading( "Merged " + $scope.readyCount.toString() + " of " + $scope.count.toString() + " documents" );
				setTimeout(function(){ $scope.$apply(); });
				iter += 1;
				if( iter < data.length ) {
					return $scope.updateMapCell( data, iter );
				} else {
					return { "ok":true };
				}
			} else {
				if( res.errMsg ) {
					throw new Error( res.errMsg );
				}
			}
		} )
	};
	
	$scope.runMigrateRemainingBinders = function() {
		$scope.modalScope.loading( "Please waiting. Searching for data to migrate. (Remainded)" );
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.runMigrateRemainingBinders"
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				$scope.count = res.count;
				$scope.dataAfterSapMigration = res.data;
				return $scope.modalScope.confirm( "Warning", res.count + " binders were been finded, are you want start merge this binders and worspaces?", "confirm")
				.then( function( res ) {
					if( res ) {	
						$scope.modalScope.loading( "Please waiting. Migration in progress..." );
						$scope.groupArray = _.chunk( $scope.dataAfterSapMigration, ( $scope.dataAfterSapMigration.length ) );
						return Promise.map( $scope.groupArray, function( data ){
							return $scope.updateMapCell( data, 0 )
						} )
						.then( function( res ) {
							$scope.readyCount = 0;
							$scope.modalScope.alert( "","All data successfully merged.", "message");
						} )
						.caught(function( err ){
							$scope.modalScope.alert( "Error",err.message, "error");
						} )	
					}
				} )
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
	};
	
	$scope.runMigrateAfterSAP = function() {
		$scope.modalScope.loading( "Please waiting. Searching for data to migrate (after SAP)." );
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.runMigrateAfterSAP"
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				$scope.count = res.count;
				$scope.dataAfterSapMigration = res.data;
				return $scope.modalScope.confirm( "Warning", res.count + " binders were been finded, are you want start merge this binders and worspaces?", "confirm")
				.then( function( res ) {
					if( res ) {	
						$scope.modalScope.loading( "Please waiting. Migration in progress..." );
						$scope.groupArray = _.chunk( $scope.dataAfterSapMigration, ( $scope.dataAfterSapMigration.length / 3 + 1 ) );
						return Promise.map( $scope.groupArray, function( data ){
							return $scope.updateMapCell( data, 0 )
						} )
						.then( function( res ) {
							$scope.readyCount = 0;
							$scope.modalScope.alert( "","All data successfully merged.", "message");
						} )
						.caught(function( err ){
							$scope.modalScope.alert( "Error",err.message, "error");
						} )	
					}
				} )
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
	};
	
	$scope.runMigrateDifferenceBinders = function( data ){
		var chunkData = _.chunk( data, ( data.length) );
		;//var chunkData = _.chunk( data, ( data.length / 3 + 1 ) );
		return Promise.map( chunkData, function( data1 ){
			return $scope.updateDifBindersCell( data1, 0 )
		} )
		.then( function( res ) {
			$scope.readyCount = 0;
			return true;
		} )
		.caught(function( err ){
			throw new Error( err.message )
		} )	
	};
	
	$scope.runMigrateDifference = function(){
		$scope.bindersCount = 0;
		$scope.filesCount = 0;
		$scope.modalScope.loading( "Please waiting. Searching for data to difference after migrate." );
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.runMigrateDifference"
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				$scope.count = res.count;
				$scope.differenceBindersData = res.data;
				return $scope.modalScope.confirm( "Warning", $scope.count + " binders were chenged since migration start. Transfer them?", "confirm")
				.then( function( res ) {
					if( res ) {
						$scope.modalScope.loading( "Please waiting. Migration in progress..." );
						return $scope.runMigrateDifferenceBinders( $scope.differenceBindersData )
						.then( function( res ) {
							$scope.readyCount = 0;
							$scope.modalScope.alert( "","All Difference has successfully fixed.", "message");
						} )
						.caught(function( err ){
							throw new Error( err.message )
						} )
					} else {
						return true
					}
				} )
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
	}
	$scope.updateWS = function() {
		
		var h = 800;
		var w = 1280;
		var left = (screen.width/2)-(w/2);
		var top = (screen.height/2)-(h/2);
		var options= "height="+h+",width="+w+",left="+left+",top="+top+",resizable=yes,menubar=no,scrollbars=yes,toolbar=yes";
		w = window.open( gv_vars.urlPrefix + "?func=kpohr.UpdateWS", "UpdateWS", options );
	}
});