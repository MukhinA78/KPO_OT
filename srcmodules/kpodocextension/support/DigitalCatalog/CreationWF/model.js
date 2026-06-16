app.factory('Model', ['$http', function() {
	function Model(data) {
		if (data) {
			this.setData(data);
		}
	};
	Model.prototype = {
		
		putValuesToMDictValue : function( val, dict_id, filteredSQL, selectedRows, node_id ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix + "/api/v2/kpodictionaries/PutValuesToMultiDictAttribute/" + val,
				data:{
					'dict_id'	: dict_id,
					'filtersSql': filteredSQL || "",
					'data'		: selectedRows || [],
 					'node_id'	: node_id || 0
				},
				headers: {
					OTCSticket: decodeURIComponent( jQ.cookie('LLCookie'))
				}
			} ) )
			.then( function( res ) {
				if( res.results.ok ) {
					return res.results.data
				} else {
					throw new Error( res.results.errMsg )
				}
			} )
			.caught( function( err ) {
				throw new Error( err.responseJSON.error )
			} )
		},
		getNewMDictValue : function() {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix + "/api/v2/kpodictionaries/generateNewValue",
				headers: {
					OTCSticket: decodeURIComponent( jQ.cookie('LLCookie'))
				}
			} ) )
			.then( function( res ) {
				if( res.results.ok ) {
					return res.results.data
				} else {
					throw new Error( res.results.errMsg )
				}
			} )
			.caught( function( err ) {
				throw new Error( err.responseJSON.error )
			} )
		},
		getUG : function( query, type ) {
			return Promise.resolve( $.ajax({
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.getUG",
					"type"	:  type,
					"query" : 	query
				}
			}) )
			.then( function( res ){
				if( res.ok ) {
					return res.data;
				} else {
					throw new Error( res.errMsg )
				}
			} );
		},
		runWTM : function( nodeID, compaundID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ddcatalog.runWTM",
					"nodeID": nodeID,
					"compaundID" : compaundID
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return Promise.resolve( true );
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		getCompletionStatuses : function( nodeID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ddcatalog.getCompletionStatusesByCompaund",
					"compaundID": nodeID
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return Promise.resolve( res.data );
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		
		getDependenciesSettings : function() {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ddcatalog.getDepSettings",
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return Promise.resolve( res.data );
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		
		setRealTimeHideDisable: function( catID, attrID, allAttrs, depSettings, value, scope ) {
			
			let conditions = [ 1, 2, 3 ];
			let attr, cKey, catKeys = Object.keys( allAttrs );
			for ( cKey of catKeys ) {
				for ( attr of allAttrs[ cKey ].Children ) {
					attr.isDisabled = false;
					attr.isHidden = false;
				}
			}
			
			let pKey;
			let res = { disabled:{}, hidden:{} };
			let exist = false;
			let _c, _k, _valuesSet = {};
			for( _c of conditions ) {
				pKey = catID + "_" + attrID + "_" + _c;
				if( !depSettings.primaryDirection[ pKey ] ) {
					exist = true;
				}
			}
			
			if( !exist ) {
				return;
			}
			
			for( _c of conditions ) {
				pKey = catID + "_" + attrID + "_" + _c;
				if( depSettings.primaryDirection[ catID + "_" + attrID + "_" + _c ] ) {
					for( _k of Object.keys( depSettings.primaryDirection[ pKey ].Secondaries ) ) {
						
						let o = depSettings.primaryDirection[ pKey ].Secondaries[ _k ];
						_valuesSet[ o.CategoryID + "_" + o.AttributeID ] = o.Value;
					}
				}
			}
			
			for( _c of conditions ) {
				pKey = catID + "_" + attrID + "_" + _c;
				
				let condition;
				if( ( depSettings.primaryDirection[ pKey ] != undefined ) ) {
					
					condition = depSettings.primaryDirection[ pKey ].Condition;
					if( !condition ) {
						continue;
					}
				} else {
					continue;
				}
				
				let sec, seconKeys = Object.keys( depSettings.primaryDirection[ catID + "_" + attrID + "_" + _c ].Secondaries );
				for( sec of seconKeys ) {
					
					let secCatID = depSettings.primaryDirection[ pKey ].Secondaries[ sec ].CategoryID;
					let secAttrID = depSettings.primaryDirection[ pKey ].Secondaries[ sec ].AttributeID;
					let secAction = depSettings.primaryDirection[ pKey ].Secondaries[ sec ].Action;
					let clear = !!depSettings.primaryDirection[ pKey ].Secondaries[ sec ].Clear;
					let attr, cKey, catKeys = Object.keys( allAttrs ), found = false;
					let secKey =  secCatID + "_" + secAttrID;
					for ( cKey of catKeys ) {
						let b = cKey.split(',');
						let attrID, catID = parseInt( b[0].slice( 1, b[0].length ) );
						if( catID != secCatID ) {
							continue;
						}
						found = false;
						for ( attr of allAttrs[ cKey ].Children ) {
							
							attrID = attr.ID;
							if( attrID == secAttrID ) {
								found = true
								break
							}
						}
						if( found && attr.instance ) {
							
							attr.instance.ngModel.isDisabled = false;
							attr.instance.ngModel.isHidden = false;
							if( secAction == 1 ) { //Hidden
								if( condition == 1 && _valuesSet[ secKey ].includes( value ) ) {
									if( clear ) {
										attr.instance.deleteValue()
									}
									res.hidden[ attrID + '_' + catID ] = attr.instance;
								}
								if( condition == 2 && !_valuesSet[ secKey ].includes( value ) ) {
									res.hidden[ attrID + '_' + catID ] = attr.instance;
								}
							}
							if( secAction == 2 ) { //Disabled
								if( condition == 1 && _valuesSet[ ssecKey ].includes( value ) ) {
									res.disabled[ attrID + '_' + catID ] = attr.instance;
								}
								if( condition == 2 && !_valuesSet[ secKey ].includes( value ) ) {
									res.disabled[ attrID + '_' + catID] = attr.instance;
								}
							}
							if( secAction == 3 ) { //Set Value
							}
						}
					}
				}
			}
			let h,d;
			for( h of Object.keys( res.hidden ) ) {
				res.hidden[ h ].ngModel.isHidden = true;
			}
			for( d of Object.keys( res.disabled ) ) {
				res.disabled[ d ].ngModel.isDisabled = true;
			}
			setTimeout( function() {
				scope.$apply();
			} );
		},
		
		setDefaultHideDisable: function( allAttrs, depSettings ) {
			
			let attrID, catID, b, attr, cKey, catKeys = Object.keys( allAttrs );
			for ( cKey of catKeys ) {
				for ( attr of allAttrs[ cKey ].Children ) {
					attr.isDisabled = false;
					attr.isHidden = false;
				}
			}
			for ( cKey of catKeys ) {
				b = cKey.split(',');
				catID = parseInt( b[0].slice( 1, b[0].length ) );
				for ( attr of allAttrs[ cKey ].Children ) {
					attrID = attr.ID;
					let status = getDisableHide( catID, attrID, allAttrs, depSettings );
					if( !attr.isDisabled ) {
						attr.isDisabled = status.disabled;
					}
					if( !attr.isHidden ) {
						attr.isHidden = status.hidden;
					}
				}
			}
			
			return allAttrs;
			
			function getDisableHide( catID, attrID, allAttrs, depSettings ) {
				let conditions = [ 1, 2, 3 ];
				let attSecKey = catID + '_' + attrID;
				if( !depSettings.secondaryDirection[ attSecKey ] ) {
					return { "disabled":false, "hidden":false }
				}
				let action = depSettings.secondaryDirection[ attSecKey ].Action;
				let primariesAttrs = depSettings.secondaryDirection[ attSecKey ].Primaries;
				let pKey, primariesKeys = Object.keys( primariesAttrs );
				let res = { "disabled":false, "hidden":false };
				//for( _c of conditions ) {
					for ( pKey of primariesKeys ) {
						let settingsPValue = primariesAttrs[ pKey ].Value;
						let pCatID = primariesAttrs[ pKey ].CategoryID, 
							pAttrID = primariesAttrs[ pKey ].AttributeID;
							pCondition = primariesAttrs[ pKey ].Condition;
						
						let pInstance = getAttrInctance( pCatID, pAttrID, allAttrs );
						if( !pInstance ) {
							continue;
						}
						let realPValue = pInstance.values[0];
						if( !pCondition ) {
							continue;
						}
						
						realPValue = ( realPValue ) ? realPValue : null;
						settingsPValue = ( settingsPValue ) ? settingsPValue.toString() : null;
						
						if( pCondition == 1 ) {
							if( !settingsPValue.includes( realPValue ) ) {
								continue;
							}
						} else if( pCondition == 2 ) {
							if( settingsPValue.includes( realPValue ) ) {
								continue;
							}
						} else {
							continue;
						}
						if( action == 1 ) { //( Hide )
							res.hidden = true;
						}
						if( action == 2 ) { //( Disable )
							res.disabled = true;
						}
						if( action == 3 ) { //( Set Value )
							// To do
							// Not very easy beacose it is server action too
						}
					}
				//}
				return res;
			}
			function getAttrInctance( _catID, _attrID, allAttrs ) {
				
				let attr, cKey, catKeys = Object.keys( allAttrs );
				for ( cKey of catKeys ) {
					let b = cKey.split(',');
					let attrID, catID = parseInt( b[0].slice( 1, b[0].length ) );
					if( catID != _catID ) {
						continue;
					}
					for ( attr of allAttrs[ cKey ].Children ) {
						attrID = attr.ID;
						if( attrID == _attrID ) {
							return attr;
						}
					}
				}
				return null;
			}
		},
		makeDependencyObject: function( depSettings ) {
			let dep, res = {
				"primaryDirection":{},
				"secondaryDirection":{}
			};
			for( dep of depSettings ) {
				// Primary direction
				let pKey = dep.primaryAttr.CategoryID + "_" + dep.primaryAttr.AttributeID + "_" + dep.primaryAttr.Condition;
				let sKey = dep.secondaryAttr.CategoryID + "_" + dep.secondaryAttr.AttributeID;
				if( !res.primaryDirection[ pKey ] ){
					res.primaryDirection[ pKey ] = {};
				}
				res.primaryDirection[ pKey ]['CategoryID'] = dep.primaryAttr.CategoryID;
				res.primaryDirection[ pKey ]['AttributeID'] = dep.primaryAttr.AttributeID;
				
				if( res.primaryDirection[ pKey ]['Value'] ) {
					
					res.primaryDirection[ pKey ]['Value']= _.union( res.primaryDirection[ pKey ]['Value'], dep.primaryAttr.Value );
				} else {
					
					res.primaryDirection[ pKey ]['Value'] = dep.primaryAttr.Value;
				}
				
				res.primaryDirection[ pKey ]['Condition'] = dep.primaryAttr.Condition;
				if( !res.primaryDirection[ pKey ]['Secondaries'] ) {
					res.primaryDirection[ pKey ]['Secondaries'] = {};
				}
				if( !res.primaryDirection[ pKey ]['Secondaries'][ sKey ] ) {
					res.primaryDirection[ pKey ]['Secondaries'][ sKey ] = {};
				}
				res.primaryDirection[ pKey ]['Secondaries'][ sKey ]['CategoryID'] = dep.secondaryAttr.CategoryID;
				res.primaryDirection[ pKey ]['Secondaries'][ sKey ]['AttributeID'] = dep.secondaryAttr.AttributeID;
				res.primaryDirection[ pKey ]['Secondaries'][ sKey ]['Action'] = dep.actions[ sKey ];
				res.primaryDirection[ pKey ]['Secondaries'][ sKey ]['Clear'] = dep.secondaryAttr.Clear;
				
				if( res.primaryDirection[ pKey ].Secondaries[ sKey ]['Value'] ) {
					
					res.primaryDirection[ pKey ].Secondaries[ sKey ]['Value']= _.union( res.primaryDirection[ pKey ]['Secondaries'][ sKey ]['Value'], dep.primaryAttr.Value );
				} else {
					
					res.primaryDirection[ pKey ].Secondaries[ sKey ]['Value'] = dep.primaryAttr.Value;
				}
				
				// Secondary direction
				if( !res.secondaryDirection[ sKey ] ){
					res.secondaryDirection[ sKey ] = {};
				}
				res.secondaryDirection[ sKey ]['CategoryID'] = dep.secondaryAttr.CategoryID;
				res.secondaryDirection[ sKey ]['AttributeID'] = dep.secondaryAttr.AttributeID;
				res.secondaryDirection[ sKey ]['Clear'] = dep.secondaryAttr.Clear;
				
				if( res.secondaryDirection[ sKey ]['Value'] ) {
					
					res.secondaryDirection[ sKey ]['Value']= _.union( res.secondaryDirection[ sKey ]['Value'], dep.primaryAttr.Value );
				} else {
					
					res.secondaryDirection[ sKey ]['Value'] = dep.primaryAttr.Value;
				}
				
				if( !res.secondaryDirection[ sKey ]['Primaries'] ) {
					res.secondaryDirection[ sKey ]['Primaries'] = {};
				}
				if( !res.secondaryDirection[ sKey ].Primaries[ pKey ] ) {
					res.secondaryDirection[ sKey ].Primaries[ pKey ] = {};
				}
				res.secondaryDirection[ sKey ].Primaries[ pKey ]['CategoryID'] = dep.primaryAttr.CategoryID;
				res.secondaryDirection[ sKey ].Primaries[ pKey ]['AttributeID'] = dep.primaryAttr.AttributeID;
				
				if( res.secondaryDirection[ sKey ].Primaries[ pKey ]['Value'] ) {
					
					res.secondaryDirection[ sKey ].Primaries[ pKey ]['Value'] = _.union( res.secondaryDirection[ sKey ].Primaries[ pKey ]['Value'], dep.primaryAttr.Value );
				} else {
					
					res.secondaryDirection[ sKey ].Primaries[ pKey ]['Value'] = dep.primaryAttr.Value;
				}
				
				res.secondaryDirection[ sKey ].Primaries[ pKey ]['Condition'] = dep.primaryAttr.Condition;
				res.secondaryDirection[ sKey ]['Action'] = dep.actions[ sKey ];
			}
			return res;
		},
		downloadDocList : function( nodeID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ddcatalog.downloadDocsXLSXList",
					"nodeID": nodeID
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					var id = res.data;
					return id;
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		downloadDocZIP : function( nodeID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ddcatalog.downloadDocZIP",
					"nodeID": nodeID
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					var id = res.data;
					return id;
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		generateDocsZIP : function( nodeID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ddcatalog.generateDocsZIP",
					"nodeID": nodeID
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return true;
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		generateDocsXLSXList : function( nodeID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ddcatalog.generateDocsXLSXList",
					"nodeID": nodeID
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return true;
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		CreatePrImmediately : function( nodeID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ddcatalog.CreatePrImmediately",
					"nodeID": nodeID
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return true;
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		saveExtAttrs : function( nodeID, data ) {
			if( data.length == 0 ) {
				return Promise.resolve( true );
			}
			let i;
			for( i = 0; i<data.length; i++ ) {
				
				if( data[i].Definition.isRequired && data[i].values.length == 0 ) {
					throw new Error( "Attribute ( " + data[i].Definition.AttributeName + " ) is required." );
				}
				
			}
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ddcatalog.saveExtAttrs",
					"nodeID": nodeID,
					"data": JSON.stringify( data )
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return Promise.resolve( true );
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		setData: function(data) {
			angular.extend(this, data);
		},
		getPosition : function ( element ) {
			var xPosition = 0;
			var yPosition = 0;
			var initialElement = element;
			
			while ( element && element != document.body/*!element.classList.contains( "modal-dialog" )*/ ) {
				xPosition += element.offsetLeft - element.scrollLeft + element.clientLeft;
				yPosition += element.offsetTop - element.scrollTop + element.clientTop;
				element = element.offsetParent;
			}
			element = initialElement
			while ( element && element != document.body/*!element.classList.contains( "modal-dialog" )*/ ) {
				yPosition -= element.scrollTop;
				element = element.parentElement;
				if( element.classList.contains( 'windowTemplate_block' ) ) {
					break
				}
			}
			
			if( yPosition + 300 > window.innerHeight ) {
				yPosition = yPosition - 300 - 35;
			}
			return { x: xPosition, y: yPosition };
		},
		saveTaskComment : function( workID, subWorkID, taskID, comment ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "kpowfextention.saveTaskComment",
					"workID": workID,
					"subWorkID": subWorkID,
					"taskID": taskID,
					"comment": comment
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return true;
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		taskDone : function( workID, subWorkID, taskID, xAction, Disposition ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "kpowfextention.taskDone",
					"workID": workID,
					"subWorkID": subWorkID,
					"taskID": taskID,
					"xAction": xAction,
					"Disposition": Disposition
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return true;
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		taskDoneAdmin : function( workID, subWorkID, taskID, xAction, Disposition, isDCAdmin ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ddcatalog.taskDoneAdmin",
					"workID": workID,
					"subWorkID": subWorkID,
					"taskID": taskID,
					"xAction": xAction,
					"Disposition": Disposition,
					"isDCAdmin": isDCAdmin
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return true;
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		InitiateWF : function( MDRCreationWFMapID, nodeID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "kpowfextention.InitiateWF",
					"mapID": MDRCreationWFMapID,
					"nodeID": nodeID
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return true;
				} else {
					throw new Error( res.errMsg )
				}
			} );
		},
		getFiles : function( parentID ) {
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ddcatalog.getFiles",
					"parentID": parentID
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return res.data;
				} else {
					throw new Error( res.errMsg )
				}
			} );
		},
		getInitWFData : function( scopeObj, taskID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ddcatalog.getInitWFData",
					"nodeID": scopeObj.nodeID,
					"mapID" : scopeObj.cs.MDRCreationWFMapID,
					"taskID" : taskID
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return res.data
				} else {
					throw new Error( res.errMsg )
				}
			} )
		},
		getUGData : function( val ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ddcatalog.getUG",
					"ugID": val
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return res.data
				} else {
					throw new Error( res.errMsg )
				}
			} )
		},
		getCurrentDictionaryStructure: function( dictID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func" : "kpodictionaries.GetCurrentDictionaryStructure", 
					"DictID" : dictID
				}
			} ) )
			.then( function( res ){
				return Promise.resolve( res );
			} )
		},
		getMDictDisplayValue: function( item, scopeObj, val ) {
			return Promise.resolve( $.ajax( {
				type: "GET",
				url: gv.urlPrefix + "/api/v2/kpodictionaries/GetMDictDisplayValue",
				data: {
					"dict_id" : scopeObj.ngModel.DictionaryID,
					"dict_table" : scopeObj.ngModel.DictionaryTableName,
					'pk': scopeObj.ngModel.CurrentPrimaryKey,
					'page':1,
					'limit':10,
					'attribute_value':(!val)?item[scopeObj.ngModel.CurrentPrimaryKey]:val
				},
				headers: {
					OTCSticket: decodeURIComponent( jQ.cookie('LLCookie'))
				}
			} ) )
			.then( function( res ){
				if( res.results.ok ) {
					var displayValue = res.results.data[0];
					$( "#" + scopeObj.prefix + "_Attr_" + scopeObj.ngModel.categoryKey[0] + "_" + scopeObj.ngModel.ID +  "_" + scopeObj.ngModel.categoryKey[1]).val( displayValue );
					scopeObj.ngModel.displayValue = displayValue;
					return true;
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught(err=>{
				throw new Error(err.message);
			})
		},
		getDictionaryData : function( item, scopeObj, val ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix + "/api/v2/kpodictionaries/getDictionaryData/" + scopeObj.ngModel.DictionaryID,
				data: {
					"func" : "kpodictionaries.GetAttrDisplayValue", 
					"currentDictionaryID" : scopeObj.ngModel.DictionaryID,
					"dictionaryTableName" : scopeObj.ngModel.DictionaryTableName,
					'CurrentPrimaryKey': scopeObj.ngModel.CurrentPrimaryKey,
					'RecordID': (!val)?item[scopeObj.ngModel.CurrentPrimaryKey]:val
				},
				headers: {
					OTCSticket: decodeURIComponent( jQ.cookie('LLCookie'))
				}
			} ) )
			.then( function( res ){
				if( res.OK ) {
					var displayValue = res.value;
					$( "#" + scopeObj.prefix + "_Attr_" + scopeObj.ngModel.categoryKey[0] + "_" + scopeObj.ngModel.ID +  "_" + scopeObj.ngModel.categoryKey[1]).val( displayValue );
					scopeObj.ngModel.displayValue = displayValue;
					if( scopeObj.ngModel.values[0] != res.RecordID ) {
						scopeObj.appScope.dirty = true;
						setTimeout( function(){
							scopeObj.$apply();
						}, 10 );
					}
					scopeObj.ngModel.values[ 0 ] = res.RecordID;
					scopeObj.visible = false;
					scopeObj.appScope.$broadcast( 'changeAttributeValue', scopeObj.ngModel );
					if( scopeObj.changeValueCallBack ){
						scopeObj.changeValueCallBack.call();
					}
					return true;
				} else {
					throw new Error( res.errMsg );
				}
			} );
		},
		getTableData : function( filters, scopeObj, cParams, val ) {
			
			var fieldFilters = _.extend({}, filters);
			delete fieldFilters['pageIndex'];
			delete fieldFilters['pageSize'];
			
			let data = {
				"dict_table" : scopeObj.ngModel.DictionaryTableName,
				"pk" : scopeObj.ngModel.CurrentPrimaryKey,
				"attribute_value" : val || 0,
				'filters': JSON.stringify(fieldFilters),
				'page': filters.pageIndex || 1,
				'limit': filters.pageSize || 20,
				'node_ver': 1
			}
			if( cParams ) {
				data['cascadeAttrsParemeters'] = JSON.stringify( cParams );
			}
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix + "/api/v2/kpodictionaries/getDictionaryData/" + scopeObj.ngModel.DictionaryID,
				data: data,
				headers: {
					OTCSticket: decodeURIComponent( jQ.cookie('LLCookie'))
				}
			} ) )
			.then( function( res ){
				if( res.results.ok ) {
					return res.results;
				} else {
					throw new Error( res.results.errMsg );
				}
			} )
		},
		getTableColumns : function( scopeObj ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix + "/api/v2/kpodictionaries/getDictionaryColumns/" + scopeObj.ngModel.DictionaryID,
				data: {
					"dict_table" : scopeObj.ngModel.DictionaryTableName,
					"pk" : scopeObj.ngModel.CurrentPrimaryKey
				},
				headers: {
					OTCSticket: decodeURIComponent( jQ.cookie('LLCookie'))
				}
			} ) )
			.then( function( res ){
				if( res.results.ok ) {
					return res.results;
				} else {
					throw new Error( res.results.errMsg );
				}
			} )
		},
		checkClearSecondaryValue : function( param ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: param
			} ) )
			.then( function( res ) {
				return Promise.resolve( res );
			} )
		},
		saveAttrs : function( attrs, nodeID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ddcatalog.saveAttrs",
					"nodeID": nodeID,
					"attrs": JSON.stringify( attrs )
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return Promise.resolve( true );
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		saveAttrsReleaseIgnore : function( attrs, nodeID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "categoryeditor.saveAttrsReleaseIgnore",
					"nodeID": nodeID,
					"attrs": JSON.stringify( attrs )
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return Promise.resolve( true );
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		deleteFile : function( nodeID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ddcatalog.deleteFile",
					"nodeID": nodeID
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return true
				} else {
					throw new Error( res.errMsg )
				}
			} )
		},
		
		getDictionaryDataForField : function( dictID, dictFieldID ) {
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "kpodictionaries.GetDictionaryColumnData",
					"dictID": dictID,
					"dictFieldID": dictFieldID
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return Promise.resolve( res.data )
				} else {
					throw new Error( res.errMsg )
				}
			} )
		},
		
		delSelectedValues : function( value, values, filteredSQL, scopeObj ) {
			
			var strValues;
			if(  values ){
				strValues = "{" + values.join( ', ' ) + "}";
			}
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix + "/api/v2/kpodictionaries/RemoveValuesToMultiDictAttribute/" + value,
				data: {
					"dict_id" : scopeObj.ngModel.DictionaryID,
					"data" : strValues,
					"filtersSql" : filteredSQL
				},
				headers: {
					OTCSticket: decodeURIComponent( jQ.cookie( 'LLCookie' ) )
				}
			} ) )
			.then( function( res ){
				if( res.results.ok ) {
					return res.results;
				} else {
					throw new Error( res.results.errMsg );
				}
			} )
		},
		
		returnHistoryData : function( value ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix + "/api/v2/kpodictionaries/returnHistoryData/" + value,
				headers: {
					OTCSticket: decodeURIComponent( jQ.cookie( 'LLCookie' ) )
				}
			} ) )
			.then( function( res ){
				if( res.results.ok ) {
					return res.results;
				} else {
					throw new Error( res.results.errMsg );
				}
			} )
		},
		
		getDataGridObjForMAttr : function ( columns, scope ) {
			return {
				//width: "600px",
				height: "100%",
				multiselect:true,
				filtering: true,
				editing: false,
				sorting: true,
				paging: true,
				pageLoading: true,
				autoload: true,
				pageSize: 30,
				pageButtonCount: 3,
				pagerFormat: "&nbsp;&nbsp; {first} {prev} {pages} {next} {last} &nbsp;&nbsp;total: {itemCount}",
				pagePrevText: "<",
				pageNextText: ">",
				pageFirstText: "<<",
				pageLastText: ">>",
				width:'100%',
				pageNavigatorNextText: "&#8230;",
				pageNavigatorPrevText: "&#8230;",
				fields: columns,
				loadIndicator: function(config) {
					var container = config.container[0];
					var spinner = new Spinner();
					return {
						show: function() {
							spinner.spin(container);
						},
						hide: function() {
							spinner.stop();
						}
					};
				},
				/*
				onRefreshed: function( args ) {
					scope.selectedRows = [];
					//sync column width on page load
					$.each( args.grid._headerGrid[0].rows[0].cells, function ( i, obj ) {
						$( args.grid._bodyGrid[0].rows[0].cells[i] ).css( "width", $( obj ).css( "width" ) );
					});
					
					//sync column width on column resize
					$( "#" + scope.prefix + "_Grid_" + scope.ngModel.categoryKey[0] + "_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1] + ' table' ).colResizable( {
						resizeMode: 'fit',
						onResize: function () {
							$.each( args.grid._headerGrid[0].rows, function ( i, row ) {
								$.each( row.cells, function ( k, obj ) {
									$(args.grid._bodyGrid[0].rows[i].cells[k]).attr( 'style','width: ' + $( obj ).css( "width" ) + '!important' );
								})
							});
						}
					});
				},
				*/
				rowClick: function( args ) {
					var row = this.rowByItem( args.item );
					var is_exist_idx = scope.selectedRows.indexOf(args.item[scope.ngModel.CurrentPrimaryKey]);
					if( is_exist_idx < 0 ) { // not exist
						scope.selectedRows.push( parseInt( args.item[scope.ngModel.CurrentPrimaryKey] ) );
						$(row).find('td').each( function(){ $(this).toggleClass( 'jsgrid-selected-hightlight' ) } );
					} else { // is exist
						scope.selectedRows.splice( is_exist_idx, 1 );
						$(row).find('td').each( function(){ $(this).removeClass( 'jsgrid-selected-hightlight' ) } );
					}
					/*
					return scope.appModel.getDictionaryData( args.item, scope )
					.then( function( res ) {
						scope.modalScope.close();
					} )
					.caught( function( err ) {
						scope.modalScope.alert( "Error", err.message, "error" );
					} )
					.finally( function() {
						scope.$apply();
					} )
					*/
				},
				controller: {
					
					loadData: function( filters ) {
						//return scope.appModel.getTableData( filters, scope, null, (scope.ngModel.values)?scope.ngModel.values[ 0 ]: null )
						return scope.appModel.getTableData( filters, scope )
						.then( function( res ) {
							scope.filteredDataSql = res.filteredDataSql;
							return {
								data : res.rawData.data,
								itemsCount : res.totalCount
							}
						} )
						.finally( function() {
							scope.selectedRows = [];
						} )
					}
				}
			}
		},
		getDataGridObjForMAttrValues : function ( columns, scope ) {
			return {
				//width: "600px",
				height: "100%",
				multiselect:true,
				filtering: true,
				editing: false,
				sorting: true,
				paging: true,
				pageLoading: true,
				autoload: true,
				pageSize: 30,
				pageButtonCount: 3,
				pagerFormat: "&nbsp;&nbsp; {first} {prev} {pages} {next} {last} &nbsp;&nbsp;total: {itemCount}",
				pagePrevText: "<",
				pageNextText: ">",
				pageFirstText: "<<",
				pageLastText: ">>",
				width:'100%',
				pageNavigatorNextText: "&#8230;",
				pageNavigatorPrevText: "&#8230;",
				fields: columns,
				loadIndicator: function(config) {
					var container = config.container[0];
					var spinner = new Spinner();
					return {
						show: function() {
							spinner.spin(container);
						},
						hide: function() {
							spinner.stop();
						}
					};
				},
				/*
				onRefreshed: function( args ) {
					scope.selectedRows = [];
					//sync column width on page load
					$.each( args.grid._headerGrid[0].rows[0].cells, function ( i, obj ) {
						$( args.grid._bodyGrid[0].rows[0].cells[i] ).css( "width", $( obj ).css( "width" ) );
					});
					
					//sync column width on column resize
					$( "#" + scope.prefix + "_Grid_" + scope.ngModel.categoryKey[0] + "_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1] + ' table' ).colResizable( {
						resizeMode: 'fit',
						onResize: function () {
							$.each( args.grid._headerGrid[0].rows, function ( i, row ) {
								$.each( row.cells, function ( k, obj ) {
									$(args.grid._bodyGrid[0].rows[i].cells[k]).attr( 'style','width: ' + $( obj ).css( "width" ) + '!important' );
								})
							});
						}
					});
				},
				*/
				rowClick: function( args ) {
					var row = this.rowByItem( args.item );
					var is_exist_idx = scope.selectedValuesRows.indexOf(args.item[scope.ngModel.CurrentPrimaryKey]);
					if( is_exist_idx < 0 ) { // not exist
						scope.selectedValuesRows.push( parseInt( args.item[scope.ngModel.CurrentPrimaryKey] ) );
						$(row).find('td').each( function(){ $(this).toggleClass( 'jsgrid-selected-hightlight' ) } );
					} else { // is exist
						scope.selectedValuesRows.splice( is_exist_idx, 1 );
						$(row).find('td').each( function(){ $(this).removeClass( 'jsgrid-selected-hightlight' ) } );
					}
					/*
					return scope.appModel.getDictionaryData( args.item, scope )
					.then( function( res ) {
						scope.modalScope.close();
					} )
					.caught( function( err ) {
						scope.modalScope.alert( "Error", err.message, "error" );
					} )
					.finally( function() {
						scope.$apply();
					} )
					*/
				},
				controller: {
					
					loadData: function( filters ) {
						return scope.appModel.getTableData( filters, scope, null, (scope.ngModel.values)?scope.ngModel.values[ 0 ]: null )
						.then( function( res ) {
							scope.filteredValuesDataSql = res.filteredDataSql;
							return {
								data : res.rawData.data,
								itemsCount : res.totalCount
							}
						} )
						.finally( function() {
							scope.selectedValuesRows = [];
						} )
					}
				}
			}
		}
	};
	return Model;
}]);