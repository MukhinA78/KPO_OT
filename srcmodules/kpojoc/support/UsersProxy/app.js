var app = angular.module('myApp', ['MavAngularDirectives']);

app.directive('maincontent', function ($window) {
	
	return function (scope, element) {
		var w = angular.element( $window );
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
					 'width': '100%',
					 'height': ( newValue.h - 270 ),
				};
			};
		}, true);
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){ 
			scope.$apply();
		});
	};
});

app.controller('proxyCtrl', function($scope, $timeout ) {
	$scope.gv = g_vars;
	$scope.existsWFMaps = $scope.gv.existsWFMaps;
	$scope.settings = [];
	$scope.availableGroups = [];
	$scope.currentGroupID = null;
	$scope.currentGroupName = "";
	$scope.selectGroupEnabled = false;
	$scope.clearDueDate = function( key ) {
		var row = _.find( $scope.settings, {'$$hashKey':key } );
		if( row ) {
			row.dateBefore = null;
			row.before = null;
		}
		setTimeout( function(){ 
			$scope.$apply();
		} );
	};
	
	$scope.browseUsers = function( fieldPrefix, key ) {
		
		var fieldKey = fieldPrefix + "_" + key
		var windowWidth = 800,
			windowHeight = 600,
			dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
			dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
			screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
			screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
			leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2 ) ) + dualScreenLeft,
			toppos = ( ( screenheight / 2 ) - ( windowHeight / 2 ) ) + dualScreenTop;
		$scope.wPopUpWindow = window.open( $scope.gv['urlPrefix'] + "?func=user.SelectUserDlg&title=Select user" +
				"&DisplayUserName&NoGroups=true" +
				"&formname=ProxyUsersForm" + 
				"&fieldprefix=" + fieldKey,
				'', 
				'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no' );
		if ( !$scope.eventInterval ) {
			$scope.eventInterval = window.setInterval( function() {
				try {
					if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow .closed ) {
						window.clearInterval( $scope.eventInterval );
						var row = _.find( $scope.settings, {'$$hashKey':key } );
						if( row ) {
							
							row[fieldPrefix+'ID'] = ( ProxyUsersForm[ fieldKey + '_ID' ] ) ? parseInt( ProxyUsersForm[ fieldKey + '_ID' ].value ) : null;
							row[fieldPrefix+'Name'] = ( ProxyUsersForm[ fieldKey + '_Name' ] ) ? ProxyUsersForm[ fieldKey + '_Name' ].value : null;
							var i, j;
							for( i = 0; i < $scope.settings.length; i++ ) {
								for( j = 0; j < $scope.settings.length; j++ ) {
									if( i > j && $scope.settings[ i ].userID == $scope.settings[ j ].userID && $scope.settings[ i ].userID && $scope.settings[ j ].userID) {
										row[fieldPrefix+'ID'] = null;
										row[fieldPrefix+'Name'] = null;
										$scope.modalScope.alert("Error", "For this user appointment has already been selected.", "error");
									}
								}
							}
						}
						$scope.eventInterval = null;
						$scope.wPopUpWindow = null;
						setTimeout( function(){ 
							$scope.$apply();
						} );
					}
				} catch (e) {
				}
			}, 300);
		}
		if ( $scope.wPopUpWindow.focus ) {
			$scope.wPopUpWindow.focus();
		}
	};
	
	$scope.removeSettingsRow = function( key ) {
		var userID, wfMapID;
		var row = _.find( $scope.settings, {'$$hashKey':key } );
		if( !row ) {
			return Promise.resolve( true );
		}
		userID = row.userID;
		wfMapID = row.WFMapID;
		
		if( !wfMapID || !userID ) {
			$scope.modalScope.alert("", "[User, WF Map] are required fields.", "message")
			.finally( function() {
				return Promise.resolve( null );
			} )
			return Promise.resolve( null );
		}
		
		Promise.resolve( $.ajax({
			type: "POST",
			url: $scope.gv.urlPrefix,
			data: {
				"func"	:	"kpojoc.removeSettingsRow",
				'userID'	:	userID,
				'wfMapID'	:	wfMapID
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				var row = _.remove( $scope.settings, { "$$hashKey":key } );
				$scope.modalScope.alert("", "Data successfuly removed", "message");
			} else {
				throw new Error( res.errMsg );
			}
		})
		.caught( function( err ) {
			$scope.modalScope.alert("Error", err.message, "error");
		})
		.finally( function(){
			setTimeout( function(){ 
				$scope.$apply();
			} );
		});
		
	};
	
	$scope.delRow = function( key ) {
		$scope.removeAssign( key )
		.then( function( res ){
			$scope.removeSettingsRow( key );
		} )
		.caught( function( err ) {
			$scope.modalScope.alert("Error", err.message, "error");
		})
		.finally( function(){
			
		});
	};
	
	$scope.addRow = function() {
		$scope.settings.push( {
			"userID":null,
			"userName":"",
			"proxyID":null,
			"proxyName":"",
			"GroupID":( $scope.currentGroupID ) ? $scope.currentGroupID : null,
			"GroupName":( $scope.currentGroupName ) ? $scope.currentGroupName : "",
			"before":null
		} );
		
		$scope.lastIndex = $scope.settings.length;
		if ( !$scope.eventInterval && $scope.settings.length > 0 ) {
			$scope.eventInterval = window.setInterval( function() {
				try {
					if ( $scope.settings[ $scope.lastIndex - 1 ].$$hashKey ) {
						window.clearInterval( $scope.eventInterval );
						$scope.eventInterval = null;
						var id = "DateBefore_" + $scope.settings[ $scope.lastIndex - 1 ].$$hashKey;
						$( "#" + id ).datepicker({ 
							dateFormat: 'yy-mm-dd', 
							timeFormat: 'hh:mm',
							changeYear: true,
							changeMonth: true,
							showButtonPanel: false,
							monthNamesShort:$scope.gv.caledar.monthNamesShort,
							monthNames:$scope.gv.caledar.monthNames,
							dayNamesMin:$scope.gv.caledar.dayNamesMin,
							dayNamesShort:$scope.gv.caledar.dayNamesShort,
							dayNames: $scope.gv.caledar.dayNames,
							prevText: $scope.gv.caledar.prevText,
							nextText: $scope.gv.caledar.nextText,
							closeText: $scope.gv.caledar.closeText,
							currentText:$scope.gv.caledar.nowText, 
							timeText: $scope.gv.caledar.timeText, 
							hourText: $scope.gv.caledar.hourText,
							minuteText: $scope.gv.caledar.minuteText,
							onSelect: function(dateText, inst) { 
								var id = inst.id;
								var hashKey = id.split('_')[1];
								var row = _.find( $scope.settings, {'$$hashKey':hashKey } );
								if( row ) {
									row.before = dateText;//moment( dateText, 'DD.MM.YYYY, h:mm:ss' ).format('YYYY-MM-DD h:mm:ss');
								}
							},
							onChangeMonthYear: function(dateText, inst) {
								
							}
						});
					}
				}
				catch (e) {
				}
			}, 10 );
		};
	};
	
	$scope.saveAndApply = function() {
		
		$scope.modalScope.loading( "Waiting..." );
		
		var newObj = $.extend(true, [], $scope.settings );
		var setting;
		for( i = newObj.length - 1; i >= 0; i-- ) {
			setting = newObj[i]; 
			if( setting ){
				if( setting['$$hashKey'] ) {
					delete setting['$$hashKey'];
				}
			};
			if( !setting.GroupID ){
				$scope.modalScope.alert("", "One or more roles is not fill.", "error");
				return false;
			}
		};
		Promise.resolve( $.ajax({
			type: "POST",
			url: $scope.gv.urlPrefix,
			data: {
				"func"	:	"kpojoc.SaveProxySettings",
				'data'	:	JSON.stringify( ( newObj )? newObj : [] )
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert("", "Data successfuly saved", "message");
			} else {
				throw new Error( res.errMsg );
			}
		})
		.caught( function( err ) {
			$scope.modalScope.alert("Error", err.message, "error");
		})
		.finally( function(){
			
		});
	};
	
	$scope.removeAssign = function( key ) {
		var proxyID, userID, byDefault, wfMapID;
		var row = _.find( $scope.settings, {'$$hashKey':key } );
		$scope.removeAssignRow = row;
		if( row ) {
			proxyID = row.proxyID;
			userID = row.userID;
			byDefault = row.byDefault;
			wfMapID = row.WFMapID;
		}
		if( !wfMapID || !proxyID || !userID ) {
			$scope.modalScope.alert("", "[User, Proxy user, WF Map] are required fields.", "message")
			.finally( function() {
				return Promise.resolve( null );
			} )
			return Promise.resolve( null );
		}
		row.byDefault = 0;
		$scope.modalScope.loading( "Waiting..." );
		return Promise.resolve( $.ajax({
			type: "POST",
			url: $scope.gv.urlPrefix,
			data: {
				"func"	:	"kpojoc.removeAssign",
				'userID':	userID,
				'byDefault': ( byDefault ) ? 1 : 0,
				'wfMapID': wfMapID
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert("", "Appointment canceled.", "message");
				$scope.removeAssignRow.proxyID = null;
				$scope.removeAssignRow.proxyName = null;
				return Promise.resolve( true );
			} else {
				throw new Error( res.errMsg );
			}
		})
		.caught( function( err ) {
			$scope.modalScope.alert("Error", err.message, "error");
		})
		.finally( function(){
			setTimeout( function(){ 
				$scope.$apply();
			} );
		});
	};
	
	$scope.init = function() {
		$scope.modalScope.loading( "Waiting..." );
		return Promise.resolve( $.ajax({
			type: "POST",
			url: $scope.gv.urlPrefix,
			data: {
				"func"	:	"kpojoc.getProxySettings"
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.settings = res.data;
				$scope.availableGroups = res.availableGroups;
				if( $scope.availableGroups.length > 1 ) {
					$scope.selectGroupEnabled = true;
				} else {
					if( $scope.availableGroups.length == 1 ){
						$scope.selectGroupEnabled = false;
						$scope.currentGroupID = $scope.availableGroups[ 0 ].id;
						$scope.currentGroupName = $scope.availableGroups[ 0 ].name;
					}
				}
				
				var i = 0;
				$scope.eventInterval = window.setInterval( function() {
					
					if( $scope.settings.length > 0 && $scope.settings[ $scope.settings.length - 1 ].$$hashKey ) {
						window.clearInterval( $scope.eventInterval );
						$scope.eventInterval = null;
						for( i = 0; i < $scope.settings.length; i++ ) {
							var id = "DateBefore_" + $scope.settings[ i ].$$hashKey;
							$( "#" + id ).datepicker( {
								dateFormat: 'yy-mm-dd',
								timeFormat: 'hh:mm',
								changeYear: true,
								changeMonth: true,
								showButtonPanel: false,
								monthNamesShort:$scope.gv.caledar.monthNamesShort,
								monthNames:$scope.gv.caledar.monthNames,
								dayNamesMin:$scope.gv.caledar.dayNamesMin,
								dayNamesShort:$scope.gv.caledar.dayNamesShort,
								dayNames: $scope.gv.caledar.dayNames,
								prevText: $scope.gv.caledar.prevText,
								nextText: $scope.gv.caledar.nextText,
								closeText: $scope.gv.caledar.closeText,
								currentText:$scope.gv.caledar.nowText, 
								timeText: $scope.gv.caledar.timeText, 
								hourText: $scope.gv.caledar.hourText,
								minuteText: $scope.gv.caledar.minuteText,
								onSelect: function(dateText, inst) { 
									var id = inst.id;
									var hashKey = id.split('_')[1];
									var row = _.find( $scope.settings, {'$$hashKey':hashKey } );
									if( row ) {
										row.before = dateText;//moment( dateText, 'DD.MM.YYYY, h:mm:ss' ).format('YYYY-MM-DD h:mm:ss');
									}
								},
								onChangeMonthYear: function(dateText, inst) { 
									
								}
							} );
							$( "#" + id ).datepicker('setDate', ( $scope.settings[ i ].before ) ? new Date( $scope.settings[ i ].before ) : null );
						}
					}
				}, 10 );
				$scope.modalScope.close();
				return true;
			} else {
				throw new Error( res.errMsg );
			}
		})
		.caught( function( err ) {
			$scope.modalScope.alert("Error", err.message, "error");
		})
		.finally( function(){
			setTimeout( function(){ 
				$scope.$apply();
			} );
		});
	};
	
	$scope.selectGroup = function( key ) {
		var row = _.find( $scope.settings, {'$$hashKey':key } );
		if( row ) {
			if( row.GroupID ){
				var gr = _.find( $scope.availableGroups, {'id':row.GroupID } );
				if( gr ) {
					row.GroupName = gr.name;
				}
			}
			setTimeout( function(){
				$scope.$apply();
			} );
		}
	};
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope.init();
		}
	}, 10 );
});