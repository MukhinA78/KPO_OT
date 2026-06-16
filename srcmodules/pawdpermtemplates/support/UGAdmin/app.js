var app = angular.module('App', ['MavAngularDirectives', 'Directives', 'ngSanitize']);

app.controller('mainCtrl', function($scope, $timeout ) {
	$scope.gv = gv;
	$scope.groups = [];
	$scope.changed = false;
	$scope.wPopUpWindow = null;
	$scope.modalScope = null;
	$scope.groupRecordModel = {'fieldValue':'groupID', 'fieldName':'oName'};
	$scope.userRecordModel = {'fieldValue':'userID', 'fieldName':'oName'};
	$scope.userData = {'userID':null, 'oName':null};
	$scope.query = "";
	$scope.isExistFull = false;
	$scope.isAD = false;
	$scope.warning = "";
	
	$scope.loadFromFile = function() {
		
		$scope.groups = [];
		$scope.userData = {'userID' : null, 'oName' : null };
		$scope.updated = false;
		$scope.warning = "";
		$timeout( () => {
			$scope.$apply();
			$timeout( () => {
				return $scope.uploadFileDialog.show( "Add file" )
				.then( function( res ) {
					if( res == null ){
						return
					}
					if( !res.ok ) {
						throw new Errtor( res.errMsg );
					}
					if( !res.data.uID ) {
						let messageContent = "";
						for( r of res.data.groups ){
							messageContent += "(<b style='color:red;'>" + r.type + "</b>)  -  <b style='color:blue;'>" + r.GName + "</b></br>";
						}
						$scope.warning = messageContent;
						$scope.userData = {'userID' : null, 'oName' : res.data.uLogin };
						$scope.modalScope.close();
						return true;
					}
					
					$scope.modalScope.close();
					$scope.userData = {'userID' : res.data.uID, 'oName' : res.data.uName };
					
					return $scope.changeUser()
					.then( function( res2 ){
						for( r of res.data.groups ) {
							if( r.type == 'Full' ) {
								$scope.isExistFull = true;
							}
							$scope.groups.unshift( { "groupID" : r.GID,"oName" : r.GName, "alreadyAdded": false, "type" : r.type } );
							
							if( !$scope.isAD && $scope.isExistFull ) {
								$scope.warning = "Mismatched license groups";
							}
						}
					} )
				} )
				.caught( function( err ) {
					setTimeout( function(){
						$scope.modalScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					$timeout( () => {$scope.$apply();}, 10 );
				} )
			} );
		} );
	};
	$scope.claearGroupList = function() {
		$scope.groups = [];
		$timeout( () => $scope.$apply() );
	}
	$scope.addSettingsRow = function() {
		if( $scope.groups.length < 500 ){
			
			$scope.groups.unshift( { "groupID" : null,"oName" : null, "alreadyAdded": false, "type" : null } );
			$scope.changed = true;
			$timeout( () => { 
				var prefix = "Group_" + $scope.groups[0].$$hashKey;
			}, 100 );
		}
	};
	$scope.getUG = function( query, type ) {
		return Promise.resolve( $.ajax({
			type: "POST",
			url	: gv.urlPrefix,
			data: {
				"func"	:	"pawdpermtemplates.getUG",
				"type"	:  type,
				"query" : 	query
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				return res.data;
			} else {
				return null;
			}
		} );
	};
	$scope.mySearchUCallback = function ( query, type ) {
		return $scope.getUG( query, type  )
		.then( function( data ){
			return data;
		} )
		.finally( function() {
			$timeout( () => $scope.$apply() );
		} )
	};
	$scope.mySearchCallback = function ( key, query, type ) {
		var row = _.find( $scope.groups, { "$$hashKey":key } );
		if( row ) {
			return $scope.getUG( query, type  )
			.then( function( data ){
				return data;
			} )
			.finally( function() {
				$timeout( () => $scope.$apply() );
			} )
		}
	};
	
	$scope.selectUG = function( prefix, settingsKey, type ) {
		
		if( settingsKey ){
			prefix = prefix + "_" + settingsKey;
		}
		if( !$scope.wPopUpWindow ) {
			var windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			if( type == 1 ) {
			$scope.wPopUpWindow = window.open( gv.urlPrefix + "?func=user.SelectUserDlg&DisplayUserName&title=" + gv.translates.selectGroupXLATEMsg + 
					"&NoUsers=true" + 
					"&formname=UGAdmin" + 
					"&fieldprefix=" + prefix, 
					'', 
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			} else if( type == 0 ) {
				$scope.wPopUpWindow = window.open( gv.urlPrefix + "?func=user.SelectUserDlg&DisplayUserName&title=" + gv.translates.selectUserXLATEMsg + 
						"&NoGroups=true" + 
						"&formname=UGAdmin" + 
						"&fieldprefix=" + prefix, 
						'', 
						'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			}
			if ( !$scope.eventInterval ) {
				$scope.eventInterval = window.setInterval( function() {
					try {
						if( $scope.wPopUpWindow  == null || $scope.wPopUpWindow.closed ) {
							window.clearInterval( $scope.eventInterval );
							var	val		=	$("#" + prefix + "_ID").val(),
								name	=	$("#" + prefix + "_Name").val();
								
							if( val && name ) {
								
								if(type == 0){
									$scope.userData.userID = val;
									$scope.userData.oName = name;
									$scope.changeUser()
								};
								var isAlreadyAdded = false;
								_.forEach( $scope.groups, function( group ) {
									if( group.groupID === val ) {
										$scope.modalScope.alert( gv.translates.message, "Group (" + name + ") has already been added to list.", "error");
										isAlreadyAdded = true;
										$("#" + prefix + "_Name").val( null );
									}
								} );
								if( !isAlreadyAdded ) {
									_.forEach( $scope.groups, function( group ) {
										if( group.$$hashKey === settingsKey ) {
											group.groupID = val;
											group.oName = name;
											
										}
									} );
									$scope.dataChange = true;
								}
							};
							$timeout( () => $scope.$apply() );
							$scope.eventInterval = null;
							$scope.wPopUpWindow = null;
						}
					} catch ( e ) { 
						$scope.modalScope.alert( gv.translates.message, e.message, "error");
					}
					wPopUpWindow = null;
				}, 300 );
			}
		} else {
			$scope.modalScope.alert( gv.translates.message, "Window already open.", "message")
		}
	};
	
	$scope.changeUser = function() {
		$scope.warning = "";
		$scope.modalScope.loading( "Waiting..." );
		var userID = parseInt( $scope.userData['userID'], 10 );
		return Promise.resolve( $.ajax( {
			type: "POST",
			url	: gv.urlPrefix,
			data: {
				"func"		:	"pawdpermtemplates.getGroupsForUser",
				"userID"	:	userID
			}
		}) )
		.then( function( res ) {
			if( res.ok ) {
				
				if( $scope.oldUser != $scope.userData['userID'] ) {
					$scope.updated = false;
				}
				$scope.oldUser = $scope.userData['userID'];
				var data = res.data;
				$scope.groups = data;
				for( g of $scope.groups ){
					if( g.oName == "AD Users" ){
						$scope.isAD = true;
					}
				}
				$timeout( () => $scope.$apply() );
				$scope.modalScope.close();
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error" );
		} )
		.finally( function() {
			$timeout( () => $scope.$apply() );
		} );
	};
	
	$scope.addToGroups = function() {
		if( $scope.userData.userID && $scope.groups.length > 0 ){
			$scope.modalScope.confirm( gv.translates.message, gv.translates.addUserToGroups, "quest")
			.then( function( res ) {
				if( res ) {
					$scope.modalScope.loading( "Waiting..." );
					var userID = parseInt( $scope.userData['userID'], 10 );
					return Promise.resolve( $.ajax( {
						type: "POST",
						url	: gv.urlPrefix,
						data: {
							"func"		:	"pawdpermtemplates.addUserToGroups",
							"userID"	:	$scope.userData.userID,
							"groups"	:	JSON.stringify( $scope.groups )
						}
					}) )
					.then( function( res ){
						if( res.ok ) {
							$scope.updated = true;
							$timeout( () => $scope.$apply() );
							$scope.modalScope.close();
							$scope.refresh();
						} else {
							throw new Error( res.errMsg );
						}
					} )
					.caught( function( err ) {
						$scope.modalScope.alert( "Error", err.message, "error" );
					} )
					.finally( function() {
						$timeout( () => $scope.$apply() );
					} );
				}
			} )
		} else {
			$scope.modalScope.alert( "Error", gv.translates.userOrGroupsNotAssogned, "error" );
		}
	};
	
	$scope.delUserOfGroup = function( key ) {
		var row = _.find( $scope.groups, { "$$hashKey":key } );
		if( row && $scope.userData.userID && row.groupID ) {
			$scope.modalScope.loading( "Waiting..." );
			return Promise.resolve( $.ajax( {
				type: "POST",
				url	: gv.urlPrefix,
				data: {
					"func"		:	"pawdpermtemplates.delUserOfGroups",
					"userID"	:	$scope.userData.userID,
					"groups"	:	JSON.stringify( [ row ] )
				}
			}) )
			.then( function( res ){
				if( res.ok ) {
					$scope.updated = true;
					$scope.modalScope.close();
					$scope.refresh();
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error" );
			} )
			.finally( function() {
				$timeout( () => $scope.$apply() );
			} );
		}
	};
	
	$scope.delOfGroups = function() {
		if( $scope.userData.userID && $scope.groups.length > 0 ){
			$scope.modalScope.confirm( gv.translates.message, gv.translates.delUserOfGroups, "quest")
			.then( function( res ) {
				if( res ) {
					$scope.modalScope.loading( "Waiting..." );
					return Promise.resolve( $.ajax( {
						type: "POST",
						url	: gv.urlPrefix,
						data: {
							"func"		:	"pawdpermtemplates.delUserOfGroups",
							"userID"	:	$scope.userData.userID,
							"groups"	:	JSON.stringify( $scope.groups )
						}
					}) )
					.then( function( res ){
						if( res.ok ) {				
							$scope.modalScope.close();
						} else {
							throw new Error( res.errMsg );
						}
					} )
					.caught( function( err ) {			
						$scope.modalScope.alert( "Error", err.message, "error" );
					} )
					.finally( function() {
						$timeout( () => $scope.$apply() );
					} );
				}
			} )
		} else {
			$scope.modalScope.alert( "Error", gv.translates.userOrGroupsNotAssogned, "error" );
		}
	};
	
	$scope.deleteGroupRow = function( key ) {
		var row = _.remove( $scope.groups, { "$$hashKey":key } );
		$timeout( () => $scope.$apply() );
	};
	
	$scope.refresh = function(){
		
		if( $scope.userData.userID ){
			$scope.changeUser();
		}
	};
	
	$scope.help = function() {
		$scope.modalScope.alert( gv.translates.help,gv.translates.help1, "message")
	};
	$scope.init = function(){
		
	};
	
	$timeout(function() {
		$scope.init();
	});
});