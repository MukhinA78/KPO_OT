app.makeMask = function ( nMask, mask ) {
	var outMask = {};
	var n;
	for ( n = 0; n <= ( nMask - 1 ); n++ ){
		if ( ( mask & 1 ) != 0 ) {
			outMask[  n.toString() ] = true;
		}	
		mask = mask >> 1;
	}
	return outMask;
};

app.crackMask = function( m ) {
	var	mask = 0;
	_.forIn( m, function( val, key ) {
		if( val ){
			mask = mask | ( 1 << key );
		}
	});
	if ( mask == 0 ) {
		return { 'ok' : false, 'mask' : mask };
	} else {
		return { 'ok' : true, 'mask' : mask };
	}
};


app.controller( 'mainCtrl', function( $scope, $timeout, $controller, SettingsModel ) {
	
	app.controllers = {'mainCtrl':$scope};
	gv.controllerInstances['mainCtrl'] = $scope;
	
	$scope.gv = gv;
	$scope.model = new SettingsModel();
	$scope.panelsIds = [
		{ pan : 'DBSettings', con : 'DBSettingsCtrl' },
		{ pan : 'ReasignLicence', con : 'ReasignLicenceCtrl' }
	];
	
	$scope.tabClick = function( panelId ) {
		$timeout( function() {
			var i;
			for (i=0; i < $scope.panelsIds.length; i++ ) {
				var pan_id = $scope.panelsIds[i].pan;
				if( pan_id !== panelId ){
					$("#" + pan_id ).removeClass( "active" );
					$("#c_" + pan_id ).addClass("hidden");
					gv.controllerInstances[ $scope.panelsIds[i].con ].isActive = false;
				} else {
					$("#" + pan_id  ).addClass( "active" );
					$("#c_" + pan_id ).removeClass( "hidden" );
					gv.controllerInstances[ $scope.panelsIds[i].con ].isActive = true;
					gv.controllerInstances[ $scope.panelsIds[i].con ].init();
				}
			};
		}, 20 );
	};
	
	$scope.checkPermissions = function() {
		return $scope.settingsModel.checkPermissions();
	};
	
	$scope.getExtAttrDef = function( catID, attrID ){
		return $scope.settingsModel.getExtAttrDef( catID, attrID );
	};
	$scope.getAttrDef = function( catID, attrID ) {
		return $scope.settingsModel.getAttrDef( catID, attrID );
	};
	$scope.getCategoryAttr = function( catID ) {
		return $scope.settingsModel.getCategoryAttr( catID );
	};
	$scope.getExtCategoryAttr = function( catID, attrID ) {
		return $scope.settingsModel.getExtCategoryAttr( catID, attrID );
	};
	
	$scope.getDictionaryFields = function( dictID ) {
		return $scope.settingsModel.getDictionaryFields( dictID );
	};
	
	$scope.selectGroup = function( key, inArray, varName, childScope ) {
		if( !childScope.wPopUpWindow ) {
			var windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			
			childScope.wPopUpWindow = window.open( childScope.gv.urlPrefix + "?func=user.SelectUserDlg&DisplayUserName&title=" + "Select group" +
					"&NoUsers=TRUE" +
					"&formname=SettingsForm" +
					"&fieldprefix=newGroup_" + key,
					'',
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !childScope.eventInterval ) {
				childScope.eventInterval = window.setInterval( function() {
					try {
						if ( childScope.wPopUpWindow  == null || childScope.wPopUpWindow.closed ) {
							window.clearInterval( childScope.eventInterval );
							if( inArray ){
								var val, name, obj = _.find( childScope.settings['permRows'], { "$$hashKey" : key } );
								if( obj ) {
									val		=	$("#newGroup_" + key + "_ID").val(),
									name	=	$("#newGroup_" + key + "_Name").val();
									obj["roleID"] = val;
									obj["roleName"] = name;
									setTimeout(function(){ 
										childScope.$apply();
									} );
								}
							} else {
								val		=	$("#newGroup_" + key + "_ID").val(),
								name	=	$("#newGroup_" + key + "_Name").val();
								childScope.settings[varName + "ID"] = val;
								childScope.settings[varName + "Name"] = name;
								setTimeout(function(){ 
									childScope.$apply();
								});
							}
							childScope.eventInterval = null;
							childScope.wPopUpWindow = null;
						}
					} catch ( e ) {
						if( console ) {
							console.log( e );
						}
					}
					wPopUpWindow = null;
				}, 300 );
			}
		};
		
		$timeout( function() {
			childScope.$apply();
		} );
	};
	
	$scope.selectUser = function( row, inArray, varName, childScope, callBackFunc ) {
		
		var key
		if( inArray ) {
			key = row.$$hashKey;
		} else {
			key = row;
		}
		if( !childScope.wPopUpWindow ) {
			var windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			
			childScope.wPopUpWindow = window.open( childScope.gv.urlPrefix + "?func=user.SelectUserDlg&DisplayUserName&title=" + "Select User" +
					"&NoGroups=TRUE" +
					"&formname=SettingsForm" +
					"&fieldprefix=" + varName + "_" + key,
					'',
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !childScope.eventInterval ) {
				childScope.eventInterval = window.setInterval( function() {
					try {
						if ( childScope.wPopUpWindow  == null || childScope.wPopUpWindow.closed ) {
							window.clearInterval( childScope.eventInterval );
							
							if( !inArray ){
								
								val		=	$("#" + varName + "_" + key + "_ID").val(),
								name	=	$("#" + varName + "_" + key + "_Name").val();
								
								childScope.newUser.newUserID = val;
								childScope.newUser.newUserID = name;
								
								callBackFunc.call();
								setTimeout(function(){ 
									childScope.$apply();
								} );
							} else {
								
							}
							childScope.eventInterval = null;
							childScope.wPopUpWindow = null;
						}
					} catch ( e ) {
						if( console ) {
							console.log( e );
						}
					}
					wPopUpWindow = null;
				}, 300 );
			}
		};
		
		$timeout( function() {
			childScope.$apply();
		} );
	};
	
	$scope.selectOtObject = function( pref, subtype, key, description, childScope ) {
		if( key ){
			pref+=key;
		}
		childScope.isError = false;
		if( !childScope.wPopUpWindow ) {
			var windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			
			childScope.wPopUpWindow = window.open( gv.urlPrefix + "?func=ll&objAction=targetBrowse&headerLabel=" + description + 
					"&selectScreen=%7B"+subtype+"%7D" + 
					"&formname=SettingsForm" + 
					"&fieldprefix=" + pref, 
					'', 
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !childScope.eventInterval ) {
				childScope.eventInterval = window.setInterval( function() {
					try {
						if ( childScope.wPopUpWindow  == null || childScope.wPopUpWindow.closed ) {
							window.clearInterval( childScope.eventInterval );
							if( key ){
								var templateItem = _.find( childScope.settings.templates, { "$$hashKey": key } );
								if( templateItem ) {
									templateItem.templateID = (SettingsForm[ pref + '_ID' ])?SettingsForm[ pref + '_ID' ].value:null;
									templateItem.templateName = (SettingsForm[ pref + '_Path' ])?SettingsForm[ pref + '_Path' ].value:null;
								}
							} else {
								childScope.settings[pref+'ID'] = (SettingsForm[ pref + '_ID' ])?SettingsForm[ pref + '_ID' ].value:null;
								childScope.settings[pref+'Name'] = (SettingsForm[ pref + '_Path' ])?SettingsForm[ pref + '_Path' ].value:null;
								setTimeout( function() { childScope.$apply(); } );
							}
							childScope.eventInterval = null;
							childScope.wPopUpWindow = null;
						}
					}
					catch (e) {
					}
				}, 300);
			}
		} else {
			childScope.modalScope.alert( "Error", "Window already open.", "error");
		}
	};
} );