app.controller( 'A9031Ctrl', function( $scope, $timeout ) {
	var self = this;
	$scope.isInit = false;
	$scope.modalScope = null;
	gvars.controllerInstances['A9031Ctrl'] = $scope;
	$scope.gv = gvars; 

	$scope.agentPartialView = $scope.gv.img + 'kpofin/settings/partialViews/agents/agent.html';
	$scope.settings = {};
	$scope.wPopUpWindow = null;
	
	$scope.doSaveAgentSettings = function( d, h, m ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gvars.url,
			data: {
				"func"		:	"sscommon.saveAgentSchedule",
				'agentID'	:	9031,
				'userID'	:	1000,
				'agentName'	:	'FinInvoicesToUser',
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
			url: gvars.url,
			data: {
				"func"	:	"kpofin.runAgentInvoicesToUser"
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert( "", "Agent executed successfully, for more info see log 9031_FinInvoicesToUser.txt" );
				return true;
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
						url: gvars.url,
						data: {
							"func"	:	"kpofin.saveAgentInvoicesToUser",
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
			url: gvars.url,
			data: {
				"func"	:	"kpofin.getAgentInvoicesToUser"	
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
			
			$scope.modalScope.close();
			$scope.settings = {
				cc:( settings.cc ) ? settings.cc : "",
				subject:( settings.subject ) ? settings.subject : "",
				reportsTemplatePath:( settings.reportsTemplatePath ) ? settings.reportsTemplatePath : "",
				sendUsersOfDepartments:( settings.sendUsersOfDepartments ) ? true : false,
				agentEnabled:( settings.agentEnabled ) ? true : false,
				// Next three rows need in the describe.
				// Schedule agent data do't save if no recive all masks. 
				// In this case, default values will be stored.
				// Similarly happens, when reading settings.
				DMask : ( settings && settings.DMask ) ? app.makeMask( 7, settings.DMask ) : app.makeMask( 7, 0 ),
				HMask : ( settings && settings.HMask ) ? app.makeMask( 24, settings.HMask ) : app.makeMask( 24, 0 ),
				MMask : ( settings && settings.MMask ) ? app.makeMask( 12, settings.MMask ) : app.makeMask( 12, 0 )
			}
			setTimeout( function() { $scope.$apply(); } );
			
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Message", err.message, "error" );
		} )
		.finally( function() {
			setTimeout( function() { $scope.$apply(); } );
			// autoresize textarea
			$("textarea").each(function () {
				this.setAttribute("style", "height:" + (this.scrollHeight) + "px;overflow-y:hidden;");
			}).on("input", function () {
				this.style.height = "auto";
				this.style.height = (this.scrollHeight) + "px";
			});
		} )
	};
} );

