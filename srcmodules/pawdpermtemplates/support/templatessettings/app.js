var app = angular.module('App', ['Directives', 'MavAngularDirectives']);
app.directive('maincontent', function ($window) {
	return function (scope, element) {
		var w = angular.element($window);
		scope.getWindowDimensions = function () {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		scope.$watch(scope.getWindowDimensions, function (newValue, oldValue) {
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			scope.style = function () {  
				 return {
					'width': ( newValue.w - 25 ),
					'height': ( newValue.h - 270 ),
					'overflow-x': 'hidden',
					'overflow-y': 'auto'
				 };
			};
			scope.style1 = function () {
				 return {
				 	'overflow-x': 'hidden',
					'overflow-y': 'auto',
				 	'min-height':100,
				 	'height': ( newValue.h - 270 - 30 - 60 )
				 };
			};
			scope.style3 = function () {
				return {
					'overflow-x': 'hidden',
					'overflow-y': 'auto',
					'min-height':100,
					'min-width':270,
					'width': ( newValue.w - ( $("#templatesGrid").width() + $("#usersGrid").width() + 40 ) ),
				};
			};
		}, true );
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){ 
			scope.$apply();
		});
	};
});
app.controller('mainCtrl', function($scope, $timeout ) {
	$scope.gv = gv;
	$scope.errorMessage = "";
	$scope.gridmessages = {
			warning: gv.translates.warning,
			dataChangeContinue: gv.translates.dataChangeContinue
	};
	$scope.perm = { 
		see: false,
		seecontents: false,
		modify: false,
		editattributes: false,
		additems: false,
		reserve: false,
		delversions: false,
		delete: false,
		editpermissions: false,
		clearOwnerRights: false
	};
	$scope.selectedTemplateRow = null;
	$scope.selectedUserRow = null;
	$scope.newTemplateDescription = null;
	$scope.newTemplateName = null;
	$scope.disableUsersPanel = true;
	$scope.disablePermPanel = true;
	$scope.dataChanged = false;
	$scope.deleteDisabled = true;
	$scope.templateSelected = false;
	$scope.userSelected = false;
	$scope.data = {
		"templateDataColumns": [ {
			name:$scope.gv['translates']['templateXLATEMsg'],
			id:"name",
			show:true,
			showHeaderText:true
		}, {
			name:"Description",
			id:"description",
			show:false
		}, {
			name:"id",
			id:"id",
			show:false
		} ],
		"usersDataColumns": [ {
			name:$scope.gv['translates']['userNameXLATEMsg'],
			id:"name",
			show:true,
			showHeaderText:true
		}, {
			name:"id",
			id:"id",
			show:false
		} ],
		"templateDataRows":[],
		"users":{},
		"permissions":{}
	};
	mplateTestDataRows = [ {
		name:"VASIYA",
		age:"45"
	},
	{
		name:"PETYA",
		age:"34"
	} ];
	$scope.isError = false;
	$scope.modalScope = null;
	$scope.wPopUpWindow = null;
	$scope.eventInterval = null;
	$scope.usersDataRows = [];
	$scope.permMask = 0;
	$scope.saveEnabled = false;
	
	$scope.editTemplate = function() {
		if( $scope.selectedTemplateRow ) {
			var	height = 145,
			width = 400;
			var marginTop	=	-1 * height/2,
				marginLeft	=	-1 * width/2;
			$("#editTemplateDialogcontent").css({'height':height, 'width':width, 'margin-top': marginTop, 'margin-left': marginLeft });
			$("#editTemplateDialog__block_page").css({'height':height-60});
			angular.element( "#editTemplateDialog" ).css( { "filter" : "alpha(opacity=80)" } ).fadeIn( 1 );
		} else {
			$scope.modalScope.alert("Error", "Template is not selected", "error");
		}	
	};
	$scope.changeTemplate = function( data ) {
		
	};
	$scope.addTemplate = function() {
		var	height = 145,
			width = 400;
		var marginTop	=	-1 * height/2,
			marginLeft	=	-1 * width/2;
		$("#addNewTemplateDialog_content").css({'height':height, 'width':width, 'margin-top': marginTop, 'margin-left': marginLeft });
		$("#addNewTemplateDialog__block_page").css({'height':height-60});
		angular.element( "#addNewTemplateDialog" ).css( { "filter" : "alpha(opacity=80)" } ).fadeIn( 1 );
	};
	$scope.delTemplate = function(){
		$scope.modalScope.confirm($scope.gv.translates.warningXLATEMsg, $scope.gv.translates.deleteTemplateXLATEMsg, "quest")
		.then( function( res ) {
			if( res ) {
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func"	:	"pawdpermtemplatesadmin.deletePermTemplate",
						"templateID": $scope.selectedTemplateRow['id']
					}
				} ) )
				.then( function( res ){
					if( res.ok ) {
						_.remove( $scope.data.templateDataRows, { "$$hashKey": $scope.selectedTemplateRow['$$hashKey'] } );
						_.remove( $scope.data['users'][ $scope.selectedTemplateRow['id'] ] );
						$scope.setMask( null );	
						$scope.disablePermPanel = true;
						$scope.disableUsersPanel = true;
						$scope.dataChanged = false;
						$scope.templateSelected = null;
						$scope.saveEnabled = false;
					} else {
						throw new Error( res.errMsg )
					}
				} )	
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert($scope.gv.translates.errorXLATEMsg, err.message, "error");
		} )
		.finally( function() {
			setTimeout( function() { $scope.$apply(); } );
		})
	};
	
	$scope.selectTemplate = function( data ) {
		if( data ) {
			$scope.perm.clearOwnerRights = ( data.clearOwnerRights )?true:false;
			$scope.deleteDisabled = false;
			$scope.selectedTemplateRow = data;
			$scope.disableUsersPanel = false;
			if( !$scope.data['permissions'][$scope.selectedTemplateRow['id']] ) {
				$scope.data['permissions'][$scope.selectedTemplateRow['id']] = {};
			}
			$scope.setMask( null );
			$scope.selectedUserRow = null;
			$scope.disablePermPanel = true;
			$scope.templateSelected = true;
			$scope.userSelected = false;
			$scope.userPanelScope.rowUnSelect();
			$scope.userPanelScope.defaultRows = $scope.data.users[$scope.selectedTemplateRow.id];
			setTimeout( function() { $scope.$apply(); } );
		}
	};
	
	$scope.selectUser = function( data ) {
		if( !data ){
			return
		}
		var _do = function( data ) {
			$scope.selectedUserRow = data;
			$scope.disablePermPanel = false;
			var mask;
			if ( !$scope.data['permissions'][$scope.selectedTemplateRow['id']][data.id] ) {
				mask = null;
				$scope.data['permissions'][$scope.selectedTemplateRow['id']][data.id] = {
					"mask": mask, 
					"userid": $scope.selectedUserRow.id, 
					"userName": $scope.selectedUserRow.name };
			} else {
				mask = $scope.data['permissions'][$scope.selectedTemplateRow['id']][data.id]['mask'];
				$scope.data['permissions'][$scope.selectedTemplateRow['id']][data.id]['mask'] = mask; 
				$scope.data['permissions'][$scope.selectedTemplateRow['id']][data.id]['userid'] = $scope.selectedUserRow.id; 
				$scope.data['permissions'][$scope.selectedTemplateRow['id']][data.id]['userName'] = $scope.selectedUserRow.name;
			}
			$scope.setMask( mask );
			$scope.userSelected = true;
			$scope.saveEnabled = true;
			setTimeout( function() { $scope.$apply(); } );
		}; 
		_do( data );
		$scope.dataChanged = false;
	};
	
	$scope.createTemplate = function( data ) {
		if( data ) {
			// Check duplicate
			var obj = _.find( $scope.data['templateDataRows'], { 'name': data['name'] } );
			if( !obj ) {
				if( data.name ) {
					$scope.data['templateDataRows'].push( data );
					$scope.data['users'][data.id] = [];
					setTimeout(function(){ 
						$scope.templatesPanelScope.$apply(); 
						var objR = _.find( $scope.templatesPanelScope.rows, {'id':data.id } )
						if( objR ) {
							$scope.templatesPanelScope.selectedRowKey = objR.$$hashKey;
							$scope.templatesPanelScope.rowClick( objR )
							$scope.selectTemplate( data );
						}
					});
					angular.element( "#addNewTemplateDialog" ).css( { "filter" : "alpha(opacity=80)" } ).fadeOut( 1 );
				} else {
					$scope.errorMessage = $scope.gv.translates.parameterNameIsEmptyXLATEMsg;
				}
			} else {
				$scope.errorMessage = $scope.gv.translates.templateWithNameIsEmptyXLATEMsg + ' (' + data['name'] + ') ' + $scope.gv.translates.alreadyExistXLATEMsg;
			}
		} else {
			$scope.errorMessage = $scope.gv.translates.incorrectTemplateDataXLATEMsg;
		}
		setTimeout( function() { $scope.$apply(); } );
	};
	
	$scope.doAddUser = function() {
			var windowWidth = 600,
			windowHeight = 440,
			dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
			dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
			screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
			screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
			leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
			toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
		$scope.wPopUpWindow = window.open( $scope.gv['urlPrefix'] + "?func=user.SelectUserDlg&title=" + encodeURIComponent($scope.gv['translates']['selectUserXLATEMsg']) + 
				"&DisplayUserName&NoGroups=FALSE" + //&NoGroupsSelectable=TRUE 
				"&formname=permTemplForm" + 
				"&fieldprefix=addUserField", 
				'', 
				'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no' );
		if ( !$scope.eventInterval ) {
			$scope.eventInterval = window.setInterval( function() {
				try {
					if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow .closed ) {
						window.clearInterval( $scope.eventInterval );
						//
						var obj = _.find( $scope.data['users'][$scope.selectedTemplateRow['id']], { 'id': document.permTemplForm.addUserField_ID.value } );
						if( !obj ) {
							//$scope.dataChanged = true;
							var uId = document.permTemplForm.addUserField_ID.value,
								uName = document.permTemplForm.addUserField_Name.value;
							if( document.permTemplForm.addUserField_ID.value ) {
								
								var initObj = {
										"name": uName,
										"id": uId
									};
								$scope.data['users'][$scope.selectedTemplateRow['id']].push( initObj );
								$scope.data['permissions'][$scope.selectedTemplateRow['id']][uId] = initObj;
								
								$scope.data['permissions'][$scope.selectedTemplateRow['id']][uId]['mask'] = null;
								$scope.data['permissions'][$scope.selectedTemplateRow['id']][uId]['userid'] = uId;
								$scope.data['permissions'][$scope.selectedTemplateRow['id']][uId]['userName'] = uName;
								
								$scope.setMask( null );
								$scope.userSelected = true;
								$scope.disablePermPanel = false;
								$scope.saveEnabled = true;
								setTimeout(function(){ 
									$scope.userPanelScope.$apply(); 
									var objR = _.find( $scope.userPanelScope.rows, {'id':uId } )
									if( objR ) {
										$scope.userPanelScope.selectedRowKey = objR.$$hashKey;
										$scope.userPanelScope.rowClick( objR )
									}
								});
								$scope.selectedUserRow = initObj;
								setTimeout(function(){ $scope.$apply(); });
							}
						} else {
							throw new Error(  $scope.gv.translates.userWithIDXLATEMsg + ' (' + document.permTemplForm.addUserField_ID.value + ') ' + $scope.gv.translates.alreadyExistXLATEMsg );
						}						
						document.permTemplForm.addUserField_ID.value = null;
						document.permTemplForm.addUserField_Name.value = null;
						document.permTemplForm.addUserField_SavedName.value = null;
						setTimeout(function(){ $scope.$apply(); });
						//
						$scope.eventInterval = null;
						$scope.wPopUpWindow = null;
					}
				} catch( e ){
					$scope.modalScope.alert($scope.gv.translates.errorXLATEMsg, e.message, "error")
					if( console ) {
						console.log( "Error: ", e );
					}
					$scope.eventInterval = null;
					$scope.wPopUpWindow = null;
				}
			}, 300 );
		} 
	};
	
	$scope.addUser = function() {
		if( $scope.dataChanged ) {
			$scope.modalScope.confirm( $scope.gv.translates.warning, $scope.gv.translates.dataChangeContinue, "warning")
			.then( function( res ){
				if( res ){
					$scope.dataChanged = false;
					setTimeout( function() { $scope.doAddUser(); } );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert($scope.gv.translates.errorXLATEMsg, err.message, "error")
			} )
			.finally( function() {
				//setTimeout( function() { $scope.$apply(); } );
			})
		} else {
			$scope.doAddUser();
		}
	};
	
	$scope.delUser = function() {
		$scope.modalScope.confirm($scope.gv.translates.warningXLATEMsg, $scope.gv.translates.deleteUserGroupXLATEMsg, "quest")
		.then( function( res ) {
			if( res ){
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func"	:	"pawdpermtemplatesadmin.deleteUserFromTemplate",
						"templateID": $scope.selectedTemplateRow['id'],
						"userID": $scope.selectedUserRow['id'],
					}
				} ) )
				.then( function( res ){
					if( res.ok ){
						_.remove( $scope.data.users[$scope.selectedTemplateRow['id']], { "$$hashKey": $scope.selectedUserRow['$$hashKey'] } );
						$scope.setMask( null );	
						$scope.userSelected = false;
						$scope.disablePermPanel = true;
						$scope.dataChanged = false;
						$scope.saveEnabled = false;
					} else {
						throw new Error( res.errMsg )
					}
				} )
			}
		})
		.caught( function( err ) {
			$scope.modalScope.alert($scope.gv.translates.errorXLATEMsg, err.message, "error")
		} )
		.finally( function() {
			setTimeout( function() { $scope.$apply(); } );
		})
	};
	
	$scope.saveCurrentSettings = function() {
		// scope.data['permissions'][$scope.selectedTemplateRow['id']][$scope.selectedUserRow.id] = $scope.getMask();
		var usersData = $scope.data['permissions'][ $scope.selectedTemplateRow['id'].toString() ];
		if( usersData ) {
			Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"pawdpermtemplatesadmin.saveTemplatesRow",
					"templateID": $scope.selectedTemplateRow['id'],
					"templateName": $scope.selectedTemplateRow['name'],
					"templateDescription": ($scope.selectedTemplateRow['description'])?$scope.selectedTemplateRow['description']:"Permssions template",
					"usersData":JSON.stringify( usersData ),
					"clearOwnerRights" : $scope.perm.clearOwnerRights
				}
			} ) )
			.then( function( res ){
				if( res.ok && res.data ){
					$scope.dataChanged = false;
					$scope.saveEnabled = false;
				} else {
					throw new Error( res.errMsg )
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert($scope.gv.translates.errorXLATEMsg, err.message, "error")
			} )
			.finally( function() {
				setTimeout( function() { $scope.$apply(); } );
			})
		} else {
			$scope.modalScope.alert($scope.gv.translates.errorXLATEMsg, $scope.gv.incorrectUserDataXLATEMsg, "error")
		}
	};
	
	$scope.setMask = function( mask ) {
		$scope.perm.see = ( ( mask & gv.permConst.pSee ) == gv.permConst.pSee );
		$scope.perm.seecontents = ( ( mask & gv.permConst.pSeeContents ) == gv.permConst.pSeeContents );
		$scope.perm.modify = ( ( mask & gv.permConst.pModify ) == gv.permConst.pModify );
		$scope.perm.editattributes = ( ( mask & gv.permConst.pEditAtts ) == gv.permConst.pEditAtts );
		$scope.perm.editpermissions = ( ( mask & gv.permConst.pEditPerms ) == gv.permConst.pEditPerms );
		$scope.perm.delversions = ( ( mask & gv.permConst.pDeleteVersions ) == gv.permConst.pDeleteVersions );
		$scope.perm.delete = ( ( mask & gv.permConst.pDelete ) == gv.permConst.pDelete );
		$scope.perm.reserve = ( ( mask & gv.permConst.pReserve ) == gv.permConst.pReserve );
		$scope.perm.additems = ( ( mask & gv.permConst.pCreate ) == gv.permConst.pCreate );
		setTimeout( function() { $scope.$apply(); } );
	};
	
	$scope.getMask = function() {
		var mask = gv.permConst.pRemove;
		if ( $scope.perm.see ) {
			mask = mask | gv.permConst.pSee;
		}
		if ( $scope.perm.seecontents ) {
			mask = mask | gv.permConst.pSeeContents;
		}	
		if ( $scope.perm.modify ) {
			mask = mask | gv.permConst.pModify;
		}
		if ( $scope.perm.editattributes ) {
			mask = mask | gv.permConst.pEditAtts;
		}
		if ( $scope.perm.editpermissions ) {
			mask = mask | gv.permConst.pEditPerms;
		}
		if ( $scope.perm.delversions ) {
			mask = mask | gv.permConst.pDeleteVersions;
		}
		if ( $scope.perm.delete ) {
			mask = mask | gv.permConst.pDelete;
		}
		if ( $scope.perm.reserve ) {
			mask = mask | gv.permConst.pReserve;
		}
		if ( $scope.perm.additems ) {
			mask = mask | gv.permConst.pCreate;
		}
		return mask;
	};
	
	$scope.changePermission = function( key ) {
		$scope.dataChanged = true;
		switch( key ){
			case 'see':
			if( $scope.perm.see ) {
				
			} else {
				$scope.perm.seecontents  = false;
				$scope.perm.modify = false;
				$scope.perm.editattributes = false;
				$scope.perm.additems = false;
				$scope.perm.reserve = false;
				$scope.perm.delversions = false;
				$scope.perm.delete = false;
				$scope.perm.editpermissions = false;
			}
			break;
			case 'seecontents':
			if( $scope.perm.seecontents ) {
					$scope.perm.see = true;
			} else {
				$scope.perm.editattributes = false;
				$scope.perm.additems = false;
				$scope.perm.reserve = false;
				$scope.perm.delversions = false;
				$scope.perm.delete = false;
				$scope.perm.editpermissions = false;
			}
			break;
			case 'modify':
			if( $scope.perm.modify ) {
					$scope.perm.see = true;
					$scope.perm.seecontents = true;
			} else {
				$scope.perm.editattributes = false;
				$scope.perm.additems = false;
				$scope.perm.reserve = false;
				$scope.perm.delversions = false;
				$scope.perm.delete = false;
				$scope.perm.editpermissions = false;
			}
			break;
			case 'editattributes':
				if( $scope.perm.editattributes ) {
						$scope.perm.see = true;
						$scope.perm.seecontents = true;
						$scope.perm.modify = true;
				} else {
					$scope.perm.editpermissions = false;
				}
			break;
			case 'additems':
				if( $scope.perm.additems ) {
						$scope.perm.see = true;
						$scope.perm.seecontents = true;
						$scope.perm.modify = true;
				} else {
					$scope.perm.editpermissions = false;
				}
			break;
			case 'reserve':
				if( $scope.perm.reserve ) {
						$scope.perm.see = true;
						$scope.perm.seecontents = true;
						$scope.perm.modify = true;
				} else {
					$scope.perm.editpermissions = false;
				}
			break;
			case 'delversions':
				if( $scope.perm.delversions ) {
						$scope.perm.see = true;
						$scope.perm.seecontents =true;
						$scope.perm.modify = true;
						$scope.perm.delversions = true;
						$scope.perm.delete = false;
						$scope.perm.editpermissions = false;
				
				} else {
					$scope.perm.delete = false;
					$scope.perm.editpermissions = false;
				}
			break;
			case 'delete':
				if( $scope.perm.delete ) {
					$scope.perm.see = true;
					$scope.perm.seecontents = true;
					$scope.perm.modify = true;
					$scope.perm.delversions = true;
					$scope.perm.delete = true;
					editpermissions: false;
				} else {
					$scope.perm.editpermissions = false;
				}
			break;
			case 'editpermissions':
				if( $scope.perm.editpermissions ) {
					$scope.perm = { 
						see: true,
						seecontents: true,
						modify: true,
						editattributes: true,
						additems: true,
						reserve: true,
						delversions: true,
						delete: true,
						editpermissions: true
					}
				}
			break;
		};		
		$scope.data['permissions'][$scope.selectedTemplateRow['id']][$scope.selectedUserRow.id] = {
				"mask":$scope.getMask(), 
				"userid":$scope.selectedUserRow.id, 
				"userName":$scope.selectedUserRow.name
		};
		setTimeout( function() { $scope.$apply(); } );
	};
	
	$scope.reload = function() {
		window.location.reload();
	};
	
	$scope.init = function() {
		$scope.modalScope.loading($scope.gv.translates.waitingXLATEMsg);
		$("#panel-left").resizable( {
			handles: "e",
			handleSelector: "#splitter-left",
			resizeHeight: false
		} );
		$("#panel-center").resizable( {
			handles: "e",
			handleSelector: "#splitter-center",
			resizeHeight: false
		} );
		Promise.resolve( $.ajax( {
			type: "POST",
			url: gv.urlPrefix,
			data: {
				"func"	:	"pawdpermtemplatesadmin.getTemplatesData"
			}
		} ) )
		.then( function( res ){
			if( res.ok && res.data ){
				var gData = _.groupBy( res.data, function( e ) { return e.TemplateID } )
				_.forEach( gData, function( data ) {
					_.forEach( data, function( item ) {
						var template = _.find( $scope.data['templateDataRows'], { "id": item.TemplateID  } );
						if( !template ){
							$scope.data['templateDataRows'].push( {	"name"				:	item.TemplateName,
																	"id"				:	item.TemplateID,
																	"description"		:	item.TemplateDescription,
																	"clearOwnerRights"	:	item.ClearOwnerRights } );
						}
						if( !$scope.data['users'][item.TemplateID] ){
							$scope.data['users'][item.TemplateID] = [];
						}
						var user = _.find( $scope.data['users'][item.TemplateID], { "id": item.UserID  } );
						if( !user ) {
							$scope.data['users'][item.TemplateID].push( {
								"name": item.UserName,
								"id": item.UserID
							});
						}
						//$scope.data['permissions'][$scope.selectedTemplateRow['id']][$scope.selectedUserRow.id] = {"mask":$scope.getMask(), "userid":$scope.selectedUserRow.id, "userName":$scope.selectedUserRow.name};
						if( !$scope.data['permissions'][ item.TemplateID ] ) {
							$scope.data['permissions'][ item.TemplateID ] = {};
						}
						if( !$scope.data['permissions'][ item.TemplateID ][ item.UserID ] ) {
							$scope.data['permissions'][ item.TemplateID ][ item.UserID ] = {
								"mask":item.PermissionMask, 
								"userid":item.UserID, 
								"userName":item.UserName };
						}
					}); 
				} )
			} else {
				throw new Error( res.errMsg )
			}
		} )
		.caught( function( err ) {
			$scope.isError = true;
			$scope.modalScope.alert( $scope.gv.translates.errorXLATEMsg, $scope.gv.translates.incorrectUserDataXLATEMsg, "error" );
		} )
		.finally( function() {
			if( !$scope.isError ) {
				$scope.modalScope.close();
			}
			setTimeout( function() { $scope.$apply(); } );
			$scope.isError = false;
		} )
	};
	
	$timeout(function() {
		$scope.$watch('modalScope', function() {
			if( $scope.modalScope ) {
				$scope.init();
			}
		} ) 
	});
});