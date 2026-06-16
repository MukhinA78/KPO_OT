function agentExpireContractsCtrl( $scope, $timeout ) {
	$scope.isError = false;
	$scope.modalScope = null;
	$scope.wPopUpWindow = null;
	$scope.key = null;
	$scope.settingsKey = null;
	$scope.eventInterval = null;
	$scope.tr = PAWDNOTIFICATIONS_GV;
	$scope.DMask = app.makeMask( 7, 0 );
	$scope.HMask = app.makeMask( 24, 0 );
	$scope.MMask = app.makeMask( 12, 0 );	
	if( emailTemplatesData && emailTemplatesData.ok ) {
		$scope.emailTemplatesData = emailTemplatesData.data;
	} else {
		$scope.emailTemplatesData = [];
	}
	if( categoriesList && categoriesList.OK ) {
		$scope.categoriesList = categoriesList.value;
	} else {
		$scope.categoriesList = [];
	}
	if( classificationsList && classificationsList.ok ) {
		$scope.classificationsList = classificationsList.value;
	} else {
		$scope.classificationsList = [];
	}
	$scope.contractNumberAttributeList = [];
	$scope.departmentAttributeList = [];
	$scope.expireDateAttributeList = [];
	$scope.agreementTypeAttributeList = [];
	$scope.closedFlagAttributeList = [];
	$scope.extData = {
		closeContractFlag:'#',
		alreadyPassedFlag:'#',
		isActive: false,
		isSingleSend: false,
		cs_urlPrefix:'',
		sendType: 'email',
		parentType: 'Object',
		objType: 0,
		singleEmail: '',
		classifications:[],
		emailTemplateID: null,
		senderEmail:"",
		emailsData:[],
		alertsData:[],
		singleRole: {
			id: null,
			name: null
		},
		attrDefData: {
			contractNumber: {
				category: null,
				attribute: null,
				searchContainer:'bws'
			},
			department: {
				category: null,
				attribute: null,
				searchContainer:'bws'
			},
			expireDate: {
				category: null,
				attribute: null,
				searchContainer:'bws'
			},
			agreementType: {
				category: null,
				attribute: null,
				searchContainer:'bws'
			},
			closedFlag: {
				category: null,
				attribute: null,
				searchContainer:'bws'
			}
		}
	}
	$scope.permissionDisabled = false;
	$scope.roleDisabled = false;
	$scope.emailDisabled = false;
	
	$scope.tempRoleID = null;
	
	setInterval(function() {
		var valID = jQ("#SingleRole_ID").val();	
		if( valID != $scope.tempRoleID ) {
			var valName = jQ("#SingleRole_Name").val();
			$scope.tempRoleID = valID;
			$scope.extData.singleRole = {
				id: valID,
				name: valName
			}
		}
	}, 200 );
	$scope.addScheduleRow = function() {
		$scope.extData.alertsData.push( {
			alertTime:0,
			flagImg:null
		} )
	};
	$scope.deleteAlertRow = function( key ) {
		var row = _.find( $scope.extData.alertsData, { "$$hashKey": key } );
		if( row ) {
			$scope.modalScope.confirm( "Message", $scope.tr.areYouSure, "quest")
			.then( function( res ) {
				if( res ){
					_.remove( $scope.extData.alertsData, { "$$hashKey": key } );
				}
				setTimeout( function(){ $scope.$apply(); } );
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
		}
	};
	$scope.uploadAlertImg = function( key, file ) {
		
		$scope.modalScope.loading( "Waiting..." );
		var formData = new FormData();		
		// add assoc key values, this will be posts values
		formData.append("file", file, file.name);
		formData.append("upload_file", true);
		formData.append("rowKey", key);
		formData.append("fileType", file.type);
		formData.append('func', 'pawdnotificationsadmin.uploadAlertImg');
		
		return Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data		:	formData
			,processData: false
			,contentType: false
			
		}) )
		.then( function( res ){
			if( res.ok ) {	
				$scope.modalScope.close();
				return res
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
	}
	$scope.setImg = function( key ) {
		var file = document.querySelector('#img_' + key).files[0]
		if( file ){
			$scope.uploadAlertImg( key, file ) 
			.then( function( res ) {
				$scope.extData[ res.key] = "data:" + res.fileType + ";base64," + res.data;
				setTimeout( function(){ $scope.$apply(); } );
			} )
		} else {
			$scope.modalScope.alert( "Error", $scope.tr.fileIsNotSelect, "error" );
		}
	};
	$scope.uploadRowImg = function( key ) {
		var file = document.querySelector('#img_' + key).files[0]
		if( file ){
			$scope.uploadAlertImg( key, file )
			.then( function( res ) {
				var row = _.find( $scope.extData.alertsData, { "$$hashKey": res.key } );
				row.flagImg = "data:" + res.fileType + ";base64," + res.data;
				setTimeout( function(){ $scope.$apply(); } );
			} )
		} else {
			$scope.modalScope.alert( "Error", $scope.tr.fileIsNotSelect, "error" );
		}
	};
	$scope.addSendRow = function() {
		$scope.extData.emailsData.push( {
			emails:[{ address:null }],
			folders:[{ folderID:null, folderName:null }]
		} )
	};
	$scope.deleteSendRow = function( key ) {
		var row = _.find( $scope.extData.emailsData, { "$$hashKey": key } );
		if( row ) {
			$scope.modalScope.confirm( "Message", $scope.tr.areYouSure, "quest")
			.then( function( res ) {
				if( res ){
					_.remove( $scope.extData.emailsData, { "$$hashKey": key } );
				}
				setTimeout( function(){ $scope.$apply(); } );
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
		}
	};
	
	$scope.delClassifRow = function(key) {
			
		var em = _.find(  $scope.extData.classifications, { "$$hashKey": key } );
		if( em ) {
			if( $scope.extData.classifications.length > 1 ) {
				_.remove( $scope.extData.classifications, { "$$hashKey": key } );
			} else {
				$scope.extData.classifications = [{ id:null}];
			}
			setTimeout( function(){ $scope.$apply(); } );
		}
	};
	$scope.addClassifRow = function(key) {
		$scope.extData.classifications.push( { id:null} );
	};
	
	$scope.addEmailToRow = function( settingsKey, key ) {
		var row = _.find( $scope.extData.emailsData, { "$$hashKey": settingsKey } );
		if( row ) {
			row.emails.push( { address:null} )
		}
	};
	$scope.delEmailFromRow = function( settingsKey, key ) {
		var row = _.find( $scope.extData.emailsData, { "$$hashKey": settingsKey } );
		if( row ) {
			var em = _.find(  row.emails, { "$$hashKey": key } );
			if( em ) {
				if( row.emails.length > 1 ) {
					_.remove( row.emails, { "$$hashKey": key } );
				} else {
					row.emails = [{ address:null}];
				}
				setTimeout( function(){ $scope.$apply(); } );
			}
		}
	};
	$scope.addFolderToRow = function( settingsKey, key ) {
		var row = _.find( $scope.extData.emailsData, { "$$hashKey": settingsKey } );
		if( row ) {
			row.folders.push( { folderID:null, folderName:null } )
		}
	};
	$scope.delFolderFromRow = function( settingsKey, key ) {
		var row = _.find( $scope.extData.emailsData, { "$$hashKey": settingsKey } );
		if( row ) {
			var em = _.find(  row.folders, { "$$hashKey": key } );
			if( em ) {
				if( row.folders.length > 1 ) {
				_.remove( row.folders, { "$$hashKey": key } );
				} else {
					row.folders = [{ folderID:null, folderName:null }];
				}
				setTimeout( function(){ $scope.$apply(); } );
			}
		}
	};
	
	$scope.selectFolder = function( settingsKey, key ) {
		if( !$scope.wPopUpWindow ) {
			$scope.key = key;
			$scope.settingsKey = settingsKey;
			var windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			
			$scope.wPopUpWindow = window.open( urlPrefix + "?func=ll&objAction=targetBrowse&headerLabel=" + $scope.folder + 
					"&selectScreen=%7B0%7D" + 
					"&formname=settingsForm" + 
					"&fieldprefix=changedField", 
					'', 
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !$scope.eventInterval ) {
				$scope.eventInterval = window.setInterval( function() {
					try {
						if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow .closed ) {
							window.clearInterval( $scope.eventInterval );
							var row = _.find( $scope.extData.emailsData, {"$$hashKey":$scope.settingsKey} );
							if( row ) {
								var em = _.find( row.folders, { "$$hashKey": $scope.key } );
								if( em && document.settingsForm.changedField_ID.value && document.settingsForm.changedField_Path.value ) {
									em.folderID = document.settingsForm.changedField_ID.value;
									em.folderName = document.settingsForm.changedField_Path.value;
								}
							}
							document.settingsForm.changedField_ID.value = null;
							document.settingsForm.changedField_Path.value = null;
							$scope.eventInterval = null;
							$scope.wPopUpWindow = null;
						}
					} catch (e) {
					}
					setTimeout( function(){ $scope.$apply(); } );
				}, 300);
			}
		} else {
			$scope.modalScope.alert( "Warning", "Window already open.", "error") 
		}
	};
	
	$scope.changeObjType = function( val ) {
		$scope.objType = val;
		setTimeout(function(){ $scope.$apply(); });
	};
	
	$scope.getAttrsOfCategory = function( catId ) {
		return Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"		:	"sscommon.getAttrsOfCategory",
				'CatID'		:	catId
			}
		}) )
		.then( function( res ){
			if( res.OK ) {
				var attrsList = res.value;
				return attrsList;
			} else {
				throw new Error( res.errMsg );
			}
		} )
	};
	
	$scope.categoryChange = function( prefix, catId ) {
		$scope.isError = false;
		$scope.modalScope.loading( "Waiting..." );
		return $scope.getAttrsOfCategory( catId )
		.then( function( res ){
			res =_.sortByAll(res, ['DisplayName']);
			$scope[prefix + "AttributeList"] = res;
			$scope.extData.attrDefData[prefix].attribute = null;
		} )
		.caught( function( err ) {
			$scope.isError = true;
			$scope.modalScope.alert( "Error", err.message, "error") 
		} )
		.finally( function(){
			setTimeout(function(){ $scope.$apply(); });
			if( !$scope.isError ) {
				$scope.modalScope.close();
			}
		} );
	};
	$scope.changeParentType = function() {
		switch ($scope.extData.parentType ) {
			case 'WS':
			break;
			case 'Object':
			break;
		}
		setTimeout(function(){ $scope.$apply(); });
	};
	$scope.changeSendNotifyType = function() {
		switch ($scope.extData.sendType ) {
			case 'role':
				$scope.roleDisabled = false;
				$scope.emailDisabled = true;
			break;
			case 'email':
				$scope.roleDisabled = true;
				$scope.emailDisabled = false;
			break;
			case 'permission':
				$scope.roleDisabled = true;
				$scope.emailDisabled = true;
			break;
		}
		setTimeout(function(){ $scope.$apply(); });
	};
	
	$scope.clearRole = function() {
		$scope.extData.singleRole = {
			id: null,
			name: null
		};
		setTimeout(function(){ $scope.$apply(); });
	};
	
	$scope.selectRole = function() {
		var w = window.open( urlPrefix + "?func=user.SelectUserDlg&DisplayUserName&NoUsers=TRUE&formname=settingsForm&title=" + $scope.tr.selectGroup + "&fieldprefix=SingleRole", '', 'height=440,width=600,resizable=yes,scrollbars=yes,menubar=no');
	};
	
	$scope.runAgent = function() {
		$scope.isError = false;
		$scope.modalScope.loading( "Waiting..." );
		return Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"		:	"pawdnotificationsadmin.runCurrentAgent",
				'agentID'	:	app.currentAgent.id
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert( "Message",  $scope.tr.agentSuccessfullyRunning, "message");
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
		.finally( function(){
			setTimeout(function(){ $scope.$apply(); });
		} );
	};
	
	$scope.doSaveExtAgentSettings = function() {
		var newExtObj = $.extend(true, {}, $scope.extData );
		_.forEach( newExtObj['emailsData'], function( obj ) {
			var emails = [];
			var folders = [];
			delete obj['$$hashKey'];
			_.forEach( obj['emails'], function( objEmail ) {
				if( objEmail ){
					emails.push( {address:objEmail['address']});
				}
			});			
			_.forEach( obj['folders'], function( objFolder ) {
				if( objFolder ){
					folders.push( {
						folderID : objFolder['folderID'],
						folderName : objFolder['folderName'],
					})
				}
			});
			if( obj['emails'].length == 0 ) {
				emails.push( {address:""});
			}
			if( obj['folders'].length == 0 ) {
				folders.push( {
					folderID : null,
					folderName : null,
				})
			}
			obj['emails'] = emails;
			obj['folders'] = folders;
		} );
		_.forEach( newExtObj['classifications'], function( obj ) {
			delete obj['$$hashKey'];
		});
		_.forEach( newExtObj['alertsData'], function( obj ) {
			delete obj['$$hashKey'];
		});
		// sort alertsData
		var bufData = newExtObj['alertsData'];
		bufData = _.sortByOrder(bufData, ['alertTime'], ['asc']);
		newExtObj['alertsData'] = bufData;
		$scope.extData['alertsData'] = bufData;
		//
		return Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"		:	"pawdnotificationsadmin.saveExtendetAgentData",
				'agentID'	:	app.currentAgent.id,
				'userID'	:	1000,
				'agentName'	:	app.currentAgent.name,
				'data'		:	JSON.stringify( newExtObj )
			}
		}) )
		.then( function( res ){
			return res
		} )
	};
	
	$scope.doSaveAgentSettings = function( d, h, m ) {
		return Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"		:	"sscommon.saveAgentSchedule",
				'agentID'	:	app.currentAgent.id,
				'userID'	:	1000,
				'agentName'	:	app.currentAgent.name,
				'dayMask'	:	d,
				'hourMask'	:	h,
				'minuteMask':	m,
				'enabled'	:	( $scope.extData.isActive )?1:0
			}
		}) )
		.then( function( res ){
			return res;
		} )
	};
	
	$scope.saveSettings = function() {		
		var d = app.crackMask( $scope.DMask );
		var h = app.crackMask( $scope.HMask );
		var	m = app.crackMask( $scope.MMask );
		if ( d.ok && h.ok && m.ok ) {
			$scope.modalScope.loading( "Waiting..." );
			return $scope.doSaveAgentSettings( d.mask, h.mask, m.mask )
			.then( function( res ){
				if( res.ok ) {
					return $scope.doSaveExtAgentSettings()
					.then( function( res ){
						if( res.ok ) {
							$scope.modalScope.alert( "Message",   $scope.tr.dataSuccessfullySaved, "message");
						} else {
							throw new Error( res.errMsg );
						}
					} );
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function(){
				setTimeout(function(){ $scope.$apply(); });
			} );
		} else {	
			$scope.modalScope.alert( "Error", $scope.tr.badAgentConf, "error");
		} 
	};
	
	$scope.setInitialData = function( data ){
		$scope.DMask = app.makeMask( 7, data.schedule.DayMask );
		$scope.HMask = app.makeMask( 24, data.schedule.HourMask );
		$scope.MMask = app.makeMask( 12, data.schedule.MinuteMask );
		if( data.extData ) {
			$scope.extData.isActive = ( data.extData[app.currentAgent.id.toString()] && 'isActive' in data.extData[app.currentAgent.id.toString()] ) ? data.extData[app.currentAgent.id.toString()].isActive:false;
			$scope.extData.isSingleSend = ( data.extData[app.currentAgent.id.toString()] && 'isSingleSend' in data.extData[app.currentAgent.id.toString()] ) ? data.extData[app.currentAgent.id.toString()].isSingleSend:false;
			$scope.extData.cs_urlPrefix = ( data.extData[app.currentAgent.id.toString()] && 'cs_urlPrefix' in data.extData[app.currentAgent.id.toString()] ) ? data.extData[app.currentAgent.id.toString()].cs_urlPrefix:'';
			$scope.extData.emailTemplateID = ( data.extData[app.currentAgent.id.toString()] && 'emailTemplateID' in data.extData[app.currentAgent.id.toString()] ) ? data.extData[app.currentAgent.id.toString()].emailTemplateID:null;
			$scope.extData.sendType = ( data.extData[app.currentAgent.id.toString()] && 'sendType' in data.extData[app.currentAgent.id.toString()] ) ? data.extData[app.currentAgent.id.toString()].sendType:'email';
			
			$scope.extData.parentType = ( data.extData[app.currentAgent.id.toString()] && 'parentType' in data.extData[app.currentAgent.id.toString()] ) ? data.extData[app.currentAgent.id.toString()].parentType:'Object';
			$scope.extData['emailsData'] =  ( data.extData[app.currentAgent.id.toString()]['emailsData'] )?data.extData[app.currentAgent.id.toString()]['emailsData']:[];
			$scope.extData['alertsData'] =  ( data.extData[app.currentAgent.id.toString()]['alertsData'] )?data.extData[app.currentAgent.id.toString()]['alertsData']:[];
			
			$scope.extData.alreadyPassedFlag = ( data.extData[app.currentAgent.id.toString()] && 'alreadyPassedFlag' in data.extData[app.currentAgent.id.toString()] ) ? data.extData[app.currentAgent.id.toString()].alreadyPassedFlag:'#';
			$scope.extData.closeContractFlag = ( data.extData[app.currentAgent.id.toString()] && 'closeContractFlag' in data.extData[app.currentAgent.id.toString()] ) ? data.extData[app.currentAgent.id.toString()].closeContractFlag:'#';
			
			$scope.extData.objType = ( data.extData[app.currentAgent.id.toString()] && 'objType' in data.extData[app.currentAgent.id.toString()] ) ? data.extData[app.currentAgent.id.toString()].objType:0;
			$scope.extData.singleEmail = ( data.extData[app.currentAgent.id.toString()] && 'singleEmail' in data.extData[app.currentAgent.id.toString()] ) ? data.extData[app.currentAgent.id.toString()].singleEmail:'';
			$scope.extData.senderEmail = ( data.extData[app.currentAgent.id.toString()] && 'senderEmail' in data.extData[app.currentAgent.id.toString()] ) ? data.extData[app.currentAgent.id.toString()].senderEmail:'';
			$scope.extData.singleRole.id = ( data.extData[app.currentAgent.id.toString()] && 'singleRole' in data.extData[app.currentAgent.id.toString()] ) ? data.extData[app.currentAgent.id.toString()].singleRole.id:null;
			$scope.extData.singleRole.name = ( data.extData[app.currentAgent.id.toString()] && 'singleRole' in data.extData[app.currentAgent.id.toString()] ) ? data.extData[app.currentAgent.id.toString()].singleRole.name:null;
			$scope.extData.rfcName = ( data.extData[app.currentAgent.id.toString()] && 'rfcName' in data.extData[app.currentAgent.id.toString()] ) ? data.extData[app.currentAgent.id.toString()].rfcName:'';
			$scope.extData.SAPSystemID = ( data.extData[app.currentAgent.id.toString()] && 'SAPSystemID' in data.extData[app.currentAgent.id.toString()] ) ? data.extData[app.currentAgent.id.toString()].SAPSystemID:'';
			$scope.extData['classifications'] =  ( data.extData[app.currentAgent.id.toString()]['classifications'] && (data.extData[app.currentAgent.id.toString()]['classifications'].length > 0) )?data.extData[app.currentAgent.id.toString()]['classifications']:[{id:null}];
		}
		$scope.changeSendNotifyType();
	};
	
	$scope.initial = function() {
		$scope.isError = false;
		
		return app.getSchedule( 1000, app.currentAgent.id, app.currentAgent.name )
		.then( function( data ) {
			if( data.extData ) {
				var agentSettings = data.extData[app.currentAgent.id.toString()];
				if ( agentSettings && agentSettings.attrDefData ) {
					var attrKeys = _.keys( agentSettings.attrDefData )
					if( attrKeys.length > 0 ){
						return Promise.map( attrKeys, function( key ){
							var cat = data.extData[app.currentAgent.id.toString()].attrDefData[key].category;
							if ( cat ) {
								return $scope.getAttrsOfCategory(cat )
								.then( function( res ){
									return { 
										"key": key,
										"attrs": res
									};
								})
							} else {
								return null;
							}
						})
						.then( function( results ){	   
							_.forEach(results, function( el ) {
								if( el ) {
									el.attrs =_.sortByAll(el.attrs, ['DisplayName']);
									$scope[ el.key + "AttributeList"] = el.attrs;
									$scope.extData.attrDefData[ el.key ].attribute = data.extData[app.currentAgent.id.toString()].attrDefData[ el.key ].attribute;
									$scope.extData.attrDefData[ el.key ].category = data.extData[app.currentAgent.id.toString()].attrDefData[ el.key ].category;
									$scope.extData.attrDefData[ el.key ].searchContainer = ( data.extData[app.currentAgent.id.toString()].attrDefData[ el.key ].searchContainer )? data.extData[app.currentAgent.id.toString()].attrDefData[ el.key ].searchContainer:'obj' ;
									$scope.extData.attrDefData[ el.key ].defaultValue = ( data.extData[app.currentAgent.id.toString()].attrDefData[ el.key ].defaultValue )? data.extData[app.currentAgent.id.toString()].attrDefData[ el.key ].defaultValue:$scope.extData.attrDefData[ el.key ].defaultValue ;
								}
							});
							$scope.setInitialData( data );
						})
					} else {
						$scope.setInitialData( data );
					}
				} else {
					$scope.setInitialData( data );
				}
			}  else {
				$scope.setInitialData( data );
			}
		})
		.caught( function( err ) {
			$scope.isError = true;
			throw new Error( err.message );
		})
		.finally( function(){
			
			setTimeout(function(){ $scope.$apply(); });
		})
	};
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope.initial();
		}
	}, 10 );
}