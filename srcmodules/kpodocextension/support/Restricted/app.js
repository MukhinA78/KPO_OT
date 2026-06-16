var app = angular.module('restrictApp', ['MavAngularDirectives']);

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
					'width': '100%',
					'height': ( newValue.h - 275 ),
				};
			};
		}, true);
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind('load', function( e ){ 
			scope.$apply();
		});
	};
})
app.controller( 'mainCtrl', function( $scope, $timeout ) {
	
	$scope.gv = gvars;
	$scope.existsClassifications = $scope.gv.existsClassifications;
	$scope.settings = gvars.settings;
	
	$scope.selectGroup = function( key, inArray, varName ) {
		var row = _.find( $scope.settings.permRows, { "$$hashKey": key } );
		if( ( row && inArray ) || ( !row && !inArray ) ) {
			if( !$scope.wPopUpWindow ) {
				var windowWidth = 600,
					windowHeight = 440,
					dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
					dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
					screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
					screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
					leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
					toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
				
				$scope.wPopUpWindow = window.open( $scope.gv.url + "?func=user.SelectUserDlg&DisplayUserName&title=" + "Select group" +
						"&NoUsers=TRUE" +
						"&formname=SettingsForm" +
						"&fieldprefix=newGroup_" + key,
						'', 
						'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
				if ( !$scope.eventInterval ) {
					$scope.eventInterval = window.setInterval( function() {
						try {
							if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow.closed ) {
								window.clearInterval( $scope.eventInterval );
								//clearInterval( $scope.eventInterval );
								if( inArray ){
									var val, name, obj = _.find( $scope.settings['permRows'], { "$$hashKey" : key } );
									if( obj ) {
										val		=	$("#newGroup_" + key + "_ID").val(),
										name	=	$("#newGroup_" + key + "_Name").val();
										obj["roleID"] = val;
										obj["roleName"] = name;
										setTimeout(function(){ 
											$scope.$apply();
										});
									}
								} else {
									val		=	$("#newGroup_" + key + "_ID").val(),
									name	=	$("#newGroup_" + key + "_Name").val();
									$scope.settings[varName + "ID"] = val;
									$scope.settings[varName + "Name"] = name;
									setTimeout(function(){ 
										$scope.$apply();
									});
								}
								$scope.eventInterval = null;
								$scope.wPopUpWindow = null;
							}
						} catch ( e ) {
							if( console ) {
								console.log( e );
							}
						}
						wPopUpWindow = null;
					}, 300 );
				}
			}
			$timeout( function() {
				$scope.$apply();
			} );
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
			
			$scope.wPopUpWindow = window.open( gvars.url + "?func=ll&objAction=targetBrowse&headerLabel=" + "Restricted Folder" + 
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
	
	$scope.saveSettings = function() {
		$scope.settings.restrictGroupID = ( $scope.settings.restrictGroupID ) ? parseInt( $scope.settings.restrictGroupID ) : -1
		$scope.settings.RestrictedFolderID = ( $scope.settings.RestrictedFolderID ) ? parseInt( $scope.settings.RestrictedFolderID ) : -1
		$scope.settings.RestrictingClassificationID = ( $scope.settings.RestrictingClassificationID ) ? parseInt( $scope.settings.RestrictingClassificationID ) : -1 
		if( $scope.settings ) {
			
			$scope.modalScope.loading( "Waiting..." );
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gvars.url,
				data: {
					"func"	:	"kpodocex.saveRestrictSettings",
					"data"	:	JSON.stringify( $scope.settings )
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.alert( "Message", "Data successfully saved.", "message");
					return null;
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
	
	$scope.init = function() {
		
		
	};
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope.init();
		}
	}, 10 );
} )
