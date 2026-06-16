var app = angular.module('finApp', ['MavAngularDirectives', 'Directives']);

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

app.controller( 'mainCtrl', function( $scope, $timeout, $controller ) {
	app.controllers = {'mainCtrl':$scope};
	gvars.controllerInstances['mainCtrl'] = $scope;
	$scope.gv = gvars;
	$scope.panelsIds = [
		{ pan : 'FINCommonSettings', con : 'FINCommonSettingsCtrl'},
		{ pan : 'PermissionsMap', con : 'FINPermissionsMapCtrl'},
		{ pan : 'SAPSettings', con : 'SAPSettingsCtrl'},
		{ pan : 'Agents', con : 'AgentsCtrl'},
		{ pan : 'AstanaInvoices', con : 'FINAstanaInvoicesSettingsCtrl'},
		{ pan : 'FCApprovalSettings', con : 'FCApprovalSettingsCtrl'},
		{ pan : 'Signature', con : 'SignatureCtrl'},
		{ pan : 'OrigDocTrack', con : 'OrigDocTrackCtrl'},
		{ pan : 'FinMN', con : 'FinMNCtrl'},
		{ pan : 'DownloadService', con : 'DownloadServiceCtrl'},
		{ pan : 'TravelRequest', con : 'TravelRequestCtrl'},
		{ pan : 'APITest', con : 'APITestCtrl'},
		{ pan : 'BTPIntegration', con : 'BTPIntegrationCtrl'},
		{ pan : 'UploadExternalInvoicesForUser', con : 'UploadExternalInvoicesForUserCtrl'}
	];
	
	$scope.tabClick = function( panelId ) {
		var i;
		for (i=0; i < $scope.panelsIds.length; i++ ) {
			var pan_id = $scope.panelsIds[i].pan;
			if( pan_id !== panelId ){
				$("#" + pan_id ).removeClass( "active" );
				$("#c_" + pan_id ).addClass("hidden");
			} else {
				$("#" + pan_id  ).addClass( "active" );
				$("#c_" + pan_id ).removeClass( "hidden" );
				gvars.controllerInstances[ $scope.panelsIds[i].con ].init();
			}
		};
	};
	
	$scope.getCategoryAttr = function( catID ){
		if( catID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gvars.url,
				data: {
					"func"	:	"sscommon.GetAttrsOfCategory",
					"CatID"	:	catID
				}
			} ) )
			.then( function( res ){
				if( res.OK ) {
					return res.value;
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				throw new Error( err.message );
			} )
		} else {
			return Promise.resolve({"value":[]});
		}
	};
	
	$scope.getDictionaryFields = function( dictID ) {
		if( dictID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url	: gvars.url,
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
		} else {
			return Promise.resolve( {"value" : []} );
		}
	};
	
	$scope.selectGroup = function( key, inArray, varName, childScope ) {
		if( !childScope.wPopUpWindow ) {
			var windowWidth = 660,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			
			childScope.wPopUpWindow = window.open( childScope.gv.url + "?func=user.SelectUserDlg&DisplayUserName&title=" + "Select group" +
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
	
	$scope.selectUser = function( row, inArray, varName, childScope, object, objectPref ) {
		var key = ( row.$$hashKey ) ? row.$$hashKey : row;
		$scope.uRow = row;
		if( !childScope.wPopUpWindow ) {
			var windowWidth = 660,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			
			childScope.wPopUpWindow = window.open( childScope.gv.url + "?func=user.SelectUserDlg&DisplayUserName&title=" + "Select User" +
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
							if( inArray ){
								var val, name, obj = _.find( childScope.settings['permRows'], { "$$hashKey" : key } );
								if( obj ) {
									val		=	$("#user_" + key + "_ID").val(),
									name	=	$("#user_" + key + "_Name").val();
									obj["roleID"] = val;
									obj["roleName"] = name;
									setTimeout(function(){ 
										childScope.$apply();
									} );
								}
							} else {
								
								val		=	$("#user_" + key + "_ID").val(),
								name	=	$("#user_" + key + "_Name").val();
								if (object){
									object[objectPref+"ID"] = parseInt(val);
									object[objectPref+"Name"] = name;
								} else {
									if( childScope.settings.rows && $scope.uRow ) {
										var _row = _.find( childScope.settings.rows, {"$$hashKey": $scope.uRow.$$hashKey } )
										_row[varName + "ID"] = val;
										_row[varName + "Name"] = name;
									} else {
										childScope.settings[varName + "ID"] = val;
										childScope.settings[varName + "Name"] = name;
									}
									setTimeout(function(){ 
										childScope.$apply();
									});
								}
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
	
	$scope.selectOtObject = function( pref, subtype, key, description, childScope, obj, objPrefix ) {
		//if( key ){
		//	pref+=key;
		//}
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
			
			childScope.wPopUpWindow = window.open( gvars.url + "?func=ll&objAction=targetBrowse&headerLabel=" + description + 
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
								
								if( !obj ) {
									var templateItem = _.find( childScope.settings.templates, { "$$hashKey": key } );
									if( templateItem ) {
										templateItem.templateID = (SettingsForm[ pref + '_ID' ])?SettingsForm[ pref + '_ID' ].value:null;
										templateItem.templateName = (SettingsForm[ pref + '_Path' ])?SettingsForm[ pref + '_Path' ].value:null;
									}
								} else {
									obj[ objPrefix + '_ID' ] = (SettingsForm[ pref + '_ID' ])? parseInt(SettingsForm[ pref + '_ID' ].value) : null;
									obj[objPrefix + '_Path'] = (SettingsForm[ pref + '_Path' ])?SettingsForm[ pref + '_Path' ].value:null;
									obj[ objPrefix + 'ID' ] = (SettingsForm[ pref + '_ID' ])? parseInt(SettingsForm[ pref + '_ID' ].value) : null;
									obj[objPrefix + 'Name'] = (SettingsForm[ pref + '_Path' ])?SettingsForm[ pref + '_Path' ].value:null;
								}
								
							} else {
								if( !obj ) {
									objID = childScope.settings[pref+'ID'] = (SettingsForm[ pref + '_ID' ])?SettingsForm[ pref + '_ID' ].value:null;
									objName = childScope.settings[pref+'_Path'] = (SettingsForm[ pref + '_Path' ])?SettingsForm[ pref + '_Path' ].value:null;
								} else {
									obj[ objPrefix + 'ID' ] = (SettingsForm[ pref + '_ID' ])?SettingsForm[ pref + '_ID' ].value:null;
									obj[objPrefix + '_Path'] = (SettingsForm[ pref + '_Path' ])?SettingsForm[ pref + '_Path' ].value:null;
								}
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