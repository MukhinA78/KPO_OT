app.controller( 'A9016Ctrl', function( $scope, $timeout ) {
	var self = this;
	$scope.isInit = false;
	$scope.modalScope = null;
	gv_vars.controllerInstances['A9016Ctrl'] = $scope;
	$scope.gv = gv_vars; 

	$scope.agentPartialView = $scope.gv.img + 'kpohr/settings/partial_view/agents/agent.html';
	$scope.existsDictionaries = $scope.gv.existsDictionaries;
	$scope.existsDoumentTypes = $scope.gv.existsDoumentTypes;
	$scope.selectedDictionariyFields = {};
	$scope.settings = {};
	$scope.wPopUpWindow = null;
	
	$scope.addTemplate = function() {
		$scope.settings.templates.push({"value":null, "templateID":null, "templateName":""});
		var len = $scope.settings.templates.length;
	}
	
	$scope.delTemplate = function( key ) {
		var templateItem = _.find( $scope.settings.templates, { "$$hashKey": key } );
		if( templateItem ) {
			_.remove( $scope.settings.templates, { "$$hashKey": key } );
			setTimeout( function(){ $scope.$apply(); } );
		}
	}
	
	$scope.getDictionaryFields = function( dID ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"		:	"kpodictionaries.GetDictionaryFieldsNA",
				'DictID'	:	dID
			}
		} ) )
		.then( function( res ) {
			if( res.OK ) {
				return res.attrsStructure;
			} else {
				throw new Error( res.errMsg );
			}
		} )
	};
	
	$scope.changeDictionary = function() {
		var dId = $scope.settings.dictionaryId
		if( dId ) {
			$scope.modalScope.loading( "Waiting...");
			return $scope.getDictionaryFields( dId )
			.then( function( res ) {
				$scope.selectedDictionariyFields = res;
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Message", err.agentRunSuccess, "error");	
			} ) 
			.finally( function() {
				$scope.modalScope.close();
				setTimeout( function() { $scope.$apply(); } );
			} )
		}
	};
	
	$scope.selectOtObject = function( pref, subtype, key ) {
		if( key ){
			pref+=key;
		}
		$scope.isError = false;		
		if( !$scope.wPopUpWindow ) {
			var windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			
			$scope.wPopUpWindow = window.open( gv_vars.urlPrefix + "?func=ll&objAction=targetBrowse&headerLabel=" + $scope.gv.tr.PersonsFolder + 
					"&selectScreen=%7B"+subtype+"%7D" + 
					"&formname=SettingsForm" + 
					"&fieldprefix=" + pref, 
					'', 
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !$scope.eventInterval ) {
				$scope.eventInterval = window.setInterval( function() {
					try {
						if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow .closed ) {
							window.clearInterval( $scope.eventInterval );
							if( key ){
								var templateItem = _.find( $scope.settings.templates, { "$$hashKey": key } );
								if( templateItem ) {
									templateItem.templateID = (SettingsForm[ pref + '_ID' ])?SettingsForm[ pref + '_ID' ].value:null;
									templateItem.templateName = (SettingsForm[ pref + '_Path' ])?SettingsForm[ pref + '_Path' ].value:null;
								}
							} else {
								$scope.settings[pref+'ID'] = (SettingsForm[ pref + '_ID' ])?SettingsForm[ pref + '_ID' ].value:null;
								$scope.settings[pref+'Name'] = (SettingsForm[ pref + '_Path' ])?SettingsForm[ pref + '_Path' ].value:null;
							}
							$scope.eventInterval = null;
							$scope.wPopUpWindow = null;
						}
					}
					catch (e) {
					}
				}, 300);
			}
		} else {
			$scope.modalScope.alert( "Error", "Window already open.", "error");
		}
	};
	
	$scope.doSaveAgentSettings = function( d, h, m ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"		:	"sscommon.saveAgentSchedule",
				'agentID'	:	9016,
				'userID'	:	1000,
				'agentName'	:	'KpoHRSynchronizationAgent',
				'dayMask'	:	d,
				'hourMask'	:	h,
				'minuteMask':	m,
				'enabled'	:	( $scope.settings.agentEnabled )?1:0
			}
		} ) )
		.then( function( res ) {
			return res;
		} )
	};
	
	$scope.runAgentNow = function() {
		$scope.modalScope.loading( "Waiting..." );
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.runPersonnelRegisterAgent"
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert( "Message", $scope.tr.agentRunSuccess, "message");
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
	};
	
	$scope.saveSettings = function(){
		if( $scope.settings ) {
			$scope.modalScope.loading( "Waiting..." );
			// delete  incorrect data
			// if into table "templates" exist partialy fill rows, then them do not save.
			var item,i;
			for (i=$scope.settings.templates.length-1;i>=0;i--){
				item = $scope.settings.templates[i];
				if( !item.templateID || !item.value ){
					_.remove( $scope.settings.templates, { "$$hashKey": item['$$hashKey'] } );
				}
			};
			
			var newObj = $.extend( true, {}, $scope.settings );
			
			if( newObj.DMask ) {
				newObj.DMask = app.crackMask( newObj.DMask ).mask;
			};
			
			if( newObj.HMask ) {
				newObj.HMask = app.crackMask( newObj.HMask ).mask;
			};
			
			if( newObj.MMask ) {
				newObj.MMask = app.crackMask( newObj.MMask ).mask;
			};
			
			if( newObj.templates && newObj.templates.length > 0 ) {
				_.forEach( newObj.templates, function( t ) {
					
					if( t['$$hashKey'] ) {
						delete t['$$hashKey'];
					}
				} );
			};
			
			return $scope.doSaveAgentSettings( newObj.DMask, newObj.HMask, newObj.MMask )
			.then( function( res ){
				if( res.ok ) {
					return Promise.resolve( $.ajax( {
						type: "POST",
						url: gv_vars.urlPrefix,
						data: {
							"func"	:	"kpohr.SavePersonnelRegisterAgentSettings",
							"data"	:	JSON.stringify( newObj )
						}
					} ) )
					.then( function( res ){
						if( res.ok ) {
							$scope.modalScope.alert( "Message", $scope.gv.tr.SuccessfullySaved, "message");
							return null;
						} else {
							throw new Error( res.errMsg );
						}
					} )	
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
	};
	
	$scope.getSettings = function() {
		
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.getPerssonnelRegisterAgentSettings"
			}
		} ) )
		.then( function( res ){
			return res
		} )	
	};
	
	$scope.init = function() {
		$scope.modalScope.loading( "Waiting...");
		return $scope.getSettings()
		.then( function( settings ) {
			if( settings.dictionaryId ){
				
				return $scope.getDictionaryFields( settings.dictionaryId )
				.then( function( res ) {
					$scope.selectedDictionariyFields = res;
				} )
				.finally( function() {
					$scope.modalScope.close();
					$scope.settings = {
						documentTypeValue:( settings.documentTypeValue ) ? settings.documentTypeValue : null, 
						agentEnabled:( settings.agentEnabled ) ? true : false, 
						personsFolderName:( settings.personsFolderName ) ? settings.personsFolderName : "", 
						personsFolderID:( settings.personsFolderID ) ? settings.personsFolderID : null, 
						dictionaryId:( settings.dictionaryId ) ? settings.dictionaryId : null, 
						fieldId:( settings.fieldId ) ? settings.fieldId : null, 
						templates:( settings.templates ) ? settings.templates : [], 
						// Next three rows need in the describe.
						// Schedule agent data   do't save if no recive all masks. 
						// In this case, default values will be stored.
						// Similarly happens, when reading settings.
						DMask : ( settings && settings.DMask ) ? app.makeMask( 7, settings.DMask ) : app.makeMask( 7, 0 ),
						HMask : ( settings && settings.HMask ) ? app.makeMask( 24, settings.HMask ) : app.makeMask( 24, 0 ),
						MMask : ( settings && settings.MMask ) ? app.makeMask( 12, settings.MMask ) : app.makeMask( 12, 0 )
					}
					setTimeout( function() { $scope.$apply(); } );
				} )
			} else {
				$scope.modalScope.close();
				$scope.settings = {
					documentTypeValue:( settings.documentTypeValue ) ? settings.documentTypeValue : null, 
					agentEnabled:( settings.agentEnabled ) ? true : false, 
					personsFolderName:( settings.personsFolderName ) ? settings.personsFolderName : "", 
					personsFolderID:( settings.personsFolderID ) ? settings.personsFolderID : null, 
					dictionaryId:( settings.dictionaryId ) ? settings.dictionaryId : null, 
					fieldId:( settings.fieldId ) ? settings.fieldId : null, 
					templates:( settings.templates ) ? settings.templates : [],
					DMask : ( settings && settings.DMask ) ? app.makeMask( 7, settings.DMask ) : app.makeMask( 7, 0 ),
					HMask : ( settings && settings.HMask ) ? app.makeMask( 24, settings.HMask ) : app.makeMask( 24, 0 ),
					MMask : ( settings && settings.MMask ) ? app.makeMask( 12, settings.MMask ) : app.makeMask( 12, 0 )
				}
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Message", err.message, "error");
		} ) 
	};
} );