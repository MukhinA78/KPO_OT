app.controller( 'MDRCreationAgentSettingsCtrl', function( $scope, $timeout ) {
	gv.controllerInstances['MDRCreationAgentSettingsCtrl'] = $scope;
	app.controllers['MDRCreationAgentSettingsCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		gv : gv,
		settings: {},
		agentID : 9033,
		agentView : $scope.gv.imgPrefix + 'kpodocextension/DigitalCatalog/Settings/Templates/agent.html',
		startNow : function() {
			return $scope.modalScope.confirm("", "Are You sure? Do You want to run agent right now?", "quest" )
			.then( function( res ) {
				if( res ) {
					$scope.modalScope.loading( "Waiting..." );
					return Promise.resolve( $.ajax( {
						type: "POST",
						url: $scope.gv.urlPrefix,
						data: {
							"func"	:	"ddcatalog.runMDRCreationAgent"
						}
					} ) )
					.then( function( res ){
						if( res.ok ) {
							$scope.modalScope.alert( "Message", "Agent finished successfully.", "message");
							return null;
						} else {
							throw new Error( res.errMsg );
						}
					} )	
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				$timeout( () => $scope.$apply() );
			} )
		},
		doSaveAgentSettings : function( d, h, m ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: $scope.gv.urlPrefix,
				data: {
					"func"		:	"sscommon.saveAgentSchedule",
					'agentID'	:	$scope.agentID,
					'userID'	:	1000,
					'agentName'	:	'FinInvoicesToUser',
					'dayMask'	:	d,
					'hourMask'	:	h,
					'minuteMask':	m,
					'enabled'	:	( $scope.settings.agentEnabled ) ? 1 : 0
				}
			} ) )
			.then( function( res ) {
				return res;
			} )
		},
		saveSettings : function() {
			if( $scope.settings ) {
				$scope.modalScope.loading( "Waiting..." );
	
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
				
				return $scope.doSaveAgentSettings( newObj.DMask, newObj.HMask, newObj.MMask )
				.then( function( res ){
					if( res.ok ) {
						return Promise.resolve( $.ajax( {
							type: "POST",
							url: $scope.gv.urlPrefix,
							data: {
								"func"	:	"ddcatalog.saveMDRCreationAgentSettings",
								"data"	:	JSON.stringify( newObj )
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
					} else {
						throw new Error( res.errMsg );
					}
				} )		
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error");
				} )
				.finally( function() {
					$timeout( () => $scope.$apply() );
				} )
			}
		},
		init : function() {
			if( !$scope.isInit && $scope.isActive ) {
				$scope.isInit = true;
				//$scope.modalScope.loading( "Please, wait." );
				$scope.initData()
				.then( function( res ) {
					if( !res.ok ){
						throw new Error( res.errMsg );
					}
					let settings = res.data;
					$scope.settings = {
						agentEnabled:( settings.agentEnabled ) ? true : false,
						DMask : ( settings && settings.DMask ) ? app.makeMask( 7, settings.DMask ) : app.makeMask( 7, 0 ),
						HMask : ( settings && settings.HMask ) ? app.makeMask( 24, settings.HMask ) : app.makeMask( 24, 0 ),
						MMask : ( settings && settings.MMask ) ? app.makeMask( 12, settings.MMask ) : app.makeMask( 12, 0 )
					}
					$scope.modalScope.close();
				} )
				.caught( function( err ) {
					$scope.modalScope.alert( "Message", err.message, "error" );
				} )
				.finally( function() {
					$timeout( () => $scope.$apply() );
				} )
			}
		},
		initData : function() {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: $scope.gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.getMDRCreationAgentSettings"
				}
			} ) )
			.then( function( res ){
				return res
			} )	
		}
	}
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody);
			$scope.init();
		}
	}, 10 );
} )