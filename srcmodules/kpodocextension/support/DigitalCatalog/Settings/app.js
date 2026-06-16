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


app.controller( 'mainCtrl', function( $scope, $timeout, $controller, Model, SettingsModel ) {
	
	$scope.Base64 = {_keyStr:"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=",encode:function(e){var t="";var n,r,i,s,o,u,a;var f=0;e=App.Base64._utf8_encode(e);while(f<e.length){n=e.charCodeAt(f++);r=e.charCodeAt(f++);i=e.charCodeAt(f++);s=n>>2;o=(n&3)<<4|r>>4;u=(r&15)<<2|i>>6;a=i&63;if(isNaN(r)){u=a=64}else if(isNaN(i)){a=64}t=t+this._keyStr.charAt(s)+this._keyStr.charAt(o)+this._keyStr.charAt(u)+this._keyStr.charAt(a)}return t},decode:function(e){var t="";var n,r,i;var s,o,u,a;var f=0;e=e.replace(/[^A-Za-z0-9\+\/\=]/g,"");while(f<e.length){s=this._keyStr.indexOf(e.charAt(f++));o=this._keyStr.indexOf(e.charAt(f++));u=this._keyStr.indexOf(e.charAt(f++));a=this._keyStr.indexOf(e.charAt(f++));n=s<<2|o>>4;r=(o&15)<<4|u>>2;i=(u&3)<<6|a;t=t+String.fromCharCode(n);if(u!=64){t=t+String.fromCharCode(r)}if(a!=64){t=t+String.fromCharCode(i)}}t=App.Base64._utf8_decode(t);return t},_utf8_encode:function(e){e=e.replace(/\r\n/g,"\n");var t="";for(var n=0;n<e.length;n++){var r=e.charCodeAt(n);if(r<128){t+=String.fromCharCode(r)}else if(r>127&&r<2048){t+=String.fromCharCode(r>>6|192);t+=String.fromCharCode(r&63|128)}else{t+=String.fromCharCode(r>>12|224);t+=String.fromCharCode(r>>6&63|128);t+=String.fromCharCode(r&63|128)}}return t},_utf8_decode:function(e){var t="";var n=0;var r=c1=c2=0;while(n<e.length){r=e.charCodeAt(n);if(r<128){t+=String.fromCharCode(r);n++}else if(r>191&&r<224){c2=e.charCodeAt(n+1);t+=String.fromCharCode((r&31)<<6|c2&63);n+=2}else{c2=e.charCodeAt(n+1);c3=e.charCodeAt(n+2);t+=String.fromCharCode((r&15)<<12|(c2&63)<<6|c3&63);n+=3}}return t}};
		
	app.controllers = {'mainCtrl':$scope};
	gv.controllerInstances['mainCtrl'] = $scope;
	
	$scope.gv = gv;
	$scope.model = new Model();
	$scope.settingsModel = new SettingsModel();
	if( gv.isAdmin ) {
		$scope.panelsIds = [
			{ pan : 'CommonSettings', con : 'CommonSettingsCtrl' },
			{ pan : 'DCSettings', con : 'DCSettingsCtrl' },
			{ pan : 'DBSettings', con : 'DBSettingsCtrl' },
			{ pan : 'MDRCreationStepsDataMapping', con : 'MDRCreationStepsDataMappingCtrl' },
			{ pan : 'MDRCreationAgentSettings', con : 'MDRCreationAgentSettingsCtrl' },
			{ pan : 'AttrExtensionSettings', con : 'AttrExtCtrl' },
			{ pan : 'LayerAttributesDependencies', con : 'AttrDepCtrl' },
			{ pan : 'ExportToXLSXSettings', con : 'ExportToXLSXCtrl' },
			{ pan : 'XLSXUploaderSettings', con : 'XLSXUploaderCtrl' }
		];
	} else {
		$scope.panelsIds = [
			{ pan : 'DCSettings', con : 'DCSettingsCtrl' }
		];
	}
	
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
	
	$scope.selectUser = function( row, inArray, varName, childScope ) {
		var key = row.$$hashKey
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
					"&fieldprefix=user_" + key,
					'',
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !childScope.eventInterval ) {
				childScope.eventInterval = window.setInterval( function() {
					try {
						if ( childScope.wPopUpWindow  == null || childScope.wPopUpWindow.closed ) {
							window.clearInterval( childScope.eventInterval );
							
							val		=	$("#user_" + key + "_ID").val(),
							name	=	$("#user_" + key + "_Name").val();
							row[varName + "ID"] = val;
							row[varName + "Name"] = name;
							setTimeout(function(){ 
								childScope.$apply();
							});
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
	
	$scope.arrayBufferToBase64 = function( buffer ) {
		var binary = '';
		var bytes = new Uint8Array( buffer );
		var len = bytes.byteLength;
		for (var i = 0; i < len; i++) {
			binary += String.fromCharCode( bytes[ i ] );
		}
		return window.btoa( binary );
	};
	$scope.base64ToArrayBuffer = function( base64 ) {
		var binaryString = atob(base64);
		var bytes = new Uint8Array(binaryString.length);
		for (var i = 0; i < binaryString.length; i++) {
			bytes[i] = binaryString.charCodeAt(i);
		}
		return bytes.buffer;
	}
} );