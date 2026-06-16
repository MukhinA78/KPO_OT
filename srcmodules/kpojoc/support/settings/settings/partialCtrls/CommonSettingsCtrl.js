app.controller( 'CommonSettingsCtrl', function( $scope, $timeout ) {
	$scope.isInit = false;
	gv_vars.controllerInstances['CommonSettingsCtrl'] = $scope;
	$scope.tr = gv_vars.tr;
	$scope.gv = gv_vars;
	
	$scope.settings = { proxyGroups:[] };
	
	$scope.addNewProxyGroup = function() {
		$scope.settings.proxyGroups.push({'groupID':null,'groupName':null});
	};
	
	$scope.delNewProxyGroup = function( key ) {
		var row = _.find( $scope.settings.proxyGroups, { "$$hashKey": key } );
		if( row ) {
			_.remove( $scope.settings.proxyGroups, { "$$hashKey": key } );
			$timeout( function() {
				$scope.$apply();
			} );
		}
	};
	
	$scope.selectProxyGroup = function( key ) {
		var row = _.find( $scope.settings.proxyGroups, { "$$hashKey": key } );
		if( row ) {
			if( !$scope.wPopUpWindow ) {
				var windowWidth = 600,
					windowHeight = 440,
					dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
					dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
					screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
					screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
					leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
					toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
				
				$scope.wPopUpWindow = window.open( gv_vars.urlPrefix + "?func=user.SelectUserDlg&DisplayUserName&title=" + "Select group" +
						"&NoUsers=TRUE" +
						"&formname=CommonSettingsForm" +
						"&fieldprefix=newGroup_" + key,
						'', 
						'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
				if ( !$scope.eventInterval ) {
					$scope.eventInterval = window.setInterval( function() {
						try {
							if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow.closed ) {
								window.clearInterval( $scope.eventInterval );
								//clearInterval( $scope.eventInterval );
								var obj = _.find( $scope.settings['proxyGroups'], { "$$hashKey" : key } );
								if( obj ) {
									var	val		=	$("#newGroup_" + key + "_ID").val(),
										name	=	$("#newGroup_" + key + "_Name").val();
									obj["groupID"] = val;
									obj["groupName"] = name;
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
	
	$scope.saveSettings = function(){
		$scope.modalScope.loading( "Waiting..." );
		
		var newObj = $.extend(true, {}, $scope.settings );
		if( newObj.proxyGroups ) {
			var i = 0;
			for( i = newObj.proxyGroups.length - 1; i >= 0; i-- ) {
				var setting = newObj.proxyGroups[i]; 
				if( setting ){
					if( setting['$$hashKey'] ) {
						delete setting['$$hashKey'];
					}
				}
			}
		};
		return Promise.resolve( $.ajax({
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpojoc.saveCommonSettings",
				"data"	:	JSON.stringify( newObj )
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
	
	$scope.getSettings = function() {
		return Promise.resolve( $.ajax({
			type: "POST",
			url	: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpojoc.GetCommonSettings"
			}
		}) )
		.then( function( res ){
			return res;
		} )	
	};
	
	$scope.init = function() {
		if( !$scope.isInit ) {
			$scope.isInit = true;
			$scope.modalScope.loading( "Waiting..." );
			return $scope.getSettings()
			.then( function( res ){
				$scope.settings = res;
				$scope.modalScope.close();
				return;
			} )
			.caught( function( err ) {
				$scope.modalScope.alert("Error", err.message, "error");
			})
			.finally( function(){
				setTimeout( function(){
					$scope.$apply();
				} );
			});
		}
	};
} );