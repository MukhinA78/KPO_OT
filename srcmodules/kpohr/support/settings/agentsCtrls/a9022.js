app.controller( 'A9022Ctrl', function( $scope, $timeout ) {
	var self = this;
	$scope.isInit = false;
	$scope.agentPartialView = $scope.gv.img + 'kpohr/settings/partial_view/agents/agent.html';
	gv_vars.controllerInstances['A9022Ctrl'] = $scope;
	$scope.gv = gv_vars; 
	$scope.data = {};
	$scope.settings = {};
	$scope.browseFolder = function( foldername ) {
		var windowWidth = 800,
			windowHeight = 600,
			dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
			dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
			screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
			screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
			leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2 ) ) + dualScreenLeft,
			toppos = ( ( screenheight / 2 ) - ( windowHeight / 2 ) ) + dualScreenTop;
		$scope.wPopUpWindow = window.open($scope.gv.urlPrefix + "?func=ll&objAction=targetBrowse" + 
				"&headerLabel=" + $scope.gv.tr.SelectFolder +
				"&formname=configForm" + 
				"&fieldprefix=" + foldername + 
				"&selectScreen={0}" , //node subtypes, folders only
				"SelectWidget",
				'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
		if ( !$scope.eventInterval ) {
			$scope.eventInterval = window.setInterval( function() {
				try {
					if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow .closed ) {
						window.clearInterval( $scope.eventInterval );
						
						$scope.data[foldername+'_ID'] = (configForm[ foldername + '_ID' ])?configForm[ foldername + '_ID' ].value:null;
						$scope.data[foldername+'_PathSaved'] = (configForm[ foldername + '_Path' ])?configForm[ foldername + '_Path' ].value:null;
					
						$scope.eventInterval = null;
						$scope.wPopUpWindow = null;
					}
				}
				catch (e) {
				}
			}, 300);
		}
		if ( $scope.wPopUpWindow.focus )
		{
			$scope.wPopUpWindow.focus();
		}
	};
	
	$scope.doSaveAgentSettings = function( d, h, m ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"		:	"sscommon.saveAgentSchedule",
				'agentID'	:	9022,
				'userID'	:	1000,
				'agentName'	:	'KPOHRCreatePositionFoldersAgent',
				'dayMask'	:	d,
				'hourMask'	:	h,
				'minuteMask':	m,
				'enabled'	:	( $scope.data.ScheduleEnabled )?1:0
			}
		} ) )
		.then( function( res ) {
			return res;
		} )
	};
	$scope.saveParametersSettings = function() {
		var newObj = $.extend( true, {}, $scope.data );
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.SaveCreatePositionFolderAgentSettings",
				"data"	:	JSON.stringify( newObj )
			}
		} ) )
		.then( function( res ){
			return res
		} )	
	};
	
	$scope.saveAgentSettings = function() {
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
		$scope.modalScope.loading( "Waiting..." );
		return $scope.doSaveAgentSettings( newObj.DMask, newObj.HMask, newObj.MMask )
		.then( function( res ) {
			if( res.ok ) {
				return $scope.saveParametersSettings()
				.then( function ( res1 ) {
					if( res1.ok ) {
						$scope.modalScope.alert( "Message", $scope.gv.tr.SuccessfullySaved, "message");
						return true
					} else {
						throw new Error( res.errMsg );
					}
				})
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Message", err.message, "error");
		} ) 
	};
	
	$scope.getSettings = function() {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.getCreatePositionFolderAgentSettings"
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				return res
			} else {
				throw new Error( res.errMsg )
			}
		} )
	};
	
	$scope.startAgentNow = function() {
		$scope.modalScope.loading( "Waiting..." );
		$.ajax	({
			type: "POST",
			url: gv_vars.urlPrefix,
			data: "func=kpohr.CreatePositionFoldersAgentNow",
			success: function(response, status, xhr){ 
				var ct = xhr.getResponseHeader("content-type") || "";
				if (ct.indexOf('html') > -1) {
				  alert("Error dispatching request. You maybe need to log in...");
				}
				if (ct.indexOf('json') > -1) {
					if(response.ok){
						$scope.modalScope.alert( "Message",response.value, "message");
					} else {
						$scope.modalScope.alert( "Message",response.errMsg, "error");
					}
				}
				$("#ajaxloader").hide();
			  },
			error: function (jqXHR, exception) {
				var msg = '';
				if (jqXHR.status === 0) {
					msg = 'Not connect.\n Verify Network.';
				} else if (jqXHR.status == 404) {
					msg = 'Requested page not found. [404]';
				} else if (jqXHR.status == 500) {
					msg = 'Internal Server Error [500].';
				} else if (exception === 'parsererror') {
					msg = 'Requested JSON parse failed.';
				} else if (exception === 'timeout') {
					msg = 'Time out error.';
				} else if (exception === 'abort') {
					msg = 'Ajax request aborted.';
				} else {
					msg = 'Uncaught Error.\n' + jqXHR.responseText;
				}
				$scope.modalScope.alert( "Message", msg, "error");	
			}
	  	});
	};
	
	$scope.init = function() {
		$scope.modalScope.loading( "Waiting..." );
		return $scope.getSettings()
		.then( function( settings ) {
			$scope.modalScope.close();
			$scope.data = settings.data;
			$scope.settings = settings.settings;
			$scope.settings.DMask = ( $scope.settings && $scope.settings.DMask ) ? app.makeMask( 7, $scope.settings.DMask ) : app.makeMask( 7, 0 );
			$scope.settings.HMask = ( $scope.settings && $scope.settings.HMask ) ? app.makeMask( 24, $scope.settings.HMask ) : app.makeMask( 24, 0 );
			$scope.settings.MMask = ( $scope.settings && $scope.settings.MMask ) ? app.makeMask( 12, $scope.settings.MMask ) : app.makeMask( 12, 0 );
			setTimeout( function() { $scope.$apply(); } );
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Message", err.message, "error");
		} ) 
	}
} );