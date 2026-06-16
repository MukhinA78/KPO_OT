app.controller( 'OpComCtrl', function( $scope, $timeout ) {
	$scope.isInit = false;
	gv_vars.controllerInstances['OpComCtrl'] = $scope;
	$scope.tr = gv_vars.tr;
	$scope.gv = gv_vars;
	
	$scope.browseFolder = function( foldername, foldername1, selectableType ) {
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
				"&formname=OpComSettingsForm" +
				"&fieldprefix=" + foldername1 +
				"&selectScreen={" + selectableType + "}" , //node subtypes, folders only
				"SelectWidget",
				'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
		if ( !$scope.eventInterval ) {
			$scope.eventInterval = window.setInterval( function() {
				try {
					if( $scope.wPopUpWindow  == null || $scope.wPopUpWindow.closed ) {
						window.clearInterval( $scope.eventInterval );
						
						$scope.settings[foldername+'ID'] = ( OpComSettingsForm[ foldername1 + '_ID' ] ) ? OpComSettingsForm[ foldername1 + '_ID' ].value : null;
						if( $scope.settings[foldername+'ID'] ) {
							$scope.settings[foldername1+'_PathSaved'] = ( OpComSettingsForm[ foldername1 + '_Path' ] ) ? OpComSettingsForm[ foldername1 + '_Path' ].value : null;
						}
					
						$scope.eventInterval = null;
						$scope.wPopUpWindow = null;
					}
				}
				catch (e) {
				}
			}, 300);
		}
		if ( $scope.wPopUpWindow.focus ) {
			$scope.wPopUpWindow.focus();
		}
	};
	
	$scope.getSettings = function() {
		return Promise.resolve( $.ajax({
			type: "POST",
			url	: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpojoc.GetOpComSettings"
			}
		}) )
		.then( function( res ){
			return res;
		} )	
	};
	
	$scope.getExistSteps = function() {
		return Promise.resolve( $.ajax({
			type: "POST",
			url	: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpojoc.GetOpComExistSteps"
			}
		}) )
		.then( function( res ){
			return res;
		} )	
	};
	
	$scope.addCrossMailingRow = function() {
		if( !$scope.settings.crossMailingData ) {
			$scope.settings.crossMailingData = [];
		}
		$scope.settings.crossMailingData.push( {
			'stepFrom':null,
			'stepToData':[]
		} )
		$timeout( function() {
			$scope.$apply();
		});
	};
	
	$scope.addToField = function( key ) {
		var row = _.find( $scope.settings.crossMailingData, { "$$hashKey": key } );
		if( row ) {
			row.stepToData.push( {
			} );
			$timeout( function() {
				$scope.$apply();
			});
		}
	};
	
	$scope.delToField = function( key1, key2 ) {
		var row = _.find( $scope.settings.crossMailingData, { "$$hashKey": key1 } );
		if( row ) {
			var row1 = _.find( row.stepToData, { "$$hashKey": key2 } );
			if( row1 ) {
				_.remove( row.stepToData, { "$$hashKey": key2 } );
				$timeout( function() {
					$scope.$apply();
				});
			}
		}
	};
	
	$scope.delMailingRow = function( key ) {
		var row = _.find( $scope.settings.crossMailingData, { "$$hashKey": key } );
		if( row ) {
			_.remove( $scope.settings.crossMailingData, { "$$hashKey": key } );
			$timeout( function() {
				$scope.$apply();
			} );
		}
	};
	
	$scope.changeMap = function() {
		$scope.modalScope.loading( "Waiting..." );
		
		return Promise.resolve( $.ajax({
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpojoc.getMapSteps",
				'mapID'	:	$scope.settings.opComMapID
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.existsSteps = res.data;
				$scope.modalScope.close();
			} else {
				throw new Error( res.errMsg );
			}
		})
		.caught( function( err ) {
			$scope.modalScope.alert("Error", err.message, "error");
		})
		.finally( function(){
			$timeout( function() {
				$scope.$apply();
			});
		});
	};
	
	$scope.saveSettings = function(){
		$scope.modalScope.loading( "Waiting..." );
		var mainOpComFolderID = ( $scope.settings.mainOpComFolderID ) ? $scope.settings.mainOpComFolderID : 0,
			tempForDraftFolderID = ( $scope.settings.tempForDraftFolderID ) ? $scope.settings.tempForDraftFolderID : 0,
			tempForApprovedFolderID = ( $scope.settings.tempForApprovedFolderID ) ? $scope.settings.tempForApprovedFolderID : 0,
			tempForRejectedFolderID = ( $scope.settings.tempForRejectedFolderID ) ? $scope.settings.tempForRejectedFolderID : 0,
			tempForOpenFolderID = ( $scope.settings.tempForOpenFolderID ) ? $scope.settings.tempForOpenFolderID : 0,
			tempForClosedFolderID = ( $scope.settings.tempForClosedFolderID ) ? $scope.settings.tempForClosedFolderID : 0,
			approvalTemplateFolderID = ( $scope.settings.approvalTemplateFolderID ) ? $scope.settings.approvalTemplateFolderID : 0,
			APPROVAL_for_Governance_CycleTFolderID = ( $scope.settings.APPROVAL_for_Governance_CycleTFolderID ) ? $scope.settings.APPROVAL_for_Governance_CycleTFolderID : 0,
			APPROVAL_for_info_to_NOPTFolderID = ( $scope.settings.APPROVAL_for_info_to_NOPTFolderID ) ? $scope.settings.APPROVAL_for_info_to_NOPTFolderID : 0,
			APPROVAL_for_Governance_processesTFolderID = ( $scope.settings.APPROVAL_for_Governance_processesTFolderID ) ? $scope.settings.APPROVAL_for_Governance_processesTFolderID : 0,
			APPROVAL_for_MisTFolderID = ( $scope.settings.APPROVAL_for_MisTFolderID ) ? $scope.settings.APPROVAL_for_MisTFolderID : 0,
			INFOMiscTFolderID = ( $scope.settings.INFOMiscTFolderID ) ? $scope.settings.INFOMiscTFolderID : 0;
		
		$scope.settings.mainOpComFolderID = ( typeof mainOpComFolderID === 'number' ) ? mainOpComFolderID : parseInt( mainOpComFolderID );
		$scope.settings.tempForDraftFolderID = ( typeof tempForDraftFolderID === 'number' ) ? tempForDraftFolderID : parseInt( tempForDraftFolderID );
		$scope.settings.tempForApprovedFolderID = ( typeof tempForApprovedFolderID === 'number' ) ? tempForApprovedFolderID : parseInt( tempForApprovedFolderID );
		$scope.settings.tempForRejectedFolderID = ( typeof tempForRejectedFolderID === 'number' ) ? tempForRejectedFolderID : parseInt( tempForRejectedFolderID );
		$scope.settings.tempForOpenFolderID = ( typeof tempForOpenFolderID === 'number' ) ? tempForOpenFolderID : parseInt( tempForOpenFolderID );
		$scope.settings.tempForClosedFolderID = ( typeof tempForClosedFolderID === 'number' ) ? tempForClosedFolderID : parseInt( tempForClosedFolderID );
		$scope.settings.approvalTemplateFolderID = ( typeof approvalTemplateFolderID === 'number' ) ? approvalTemplateFolderID : parseInt( approvalTemplateFolderID );
		$scope.settings.APPROVAL_for_Governance_CycleTFolderID = ( typeof APPROVAL_for_Governance_CycleTFolderID === 'number' ) ? APPROVAL_for_Governance_CycleTFolderID : parseInt( APPROVAL_for_Governance_CycleTFolderID );
		$scope.settings.APPROVAL_for_info_to_NOPTFolderID = ( typeof APPROVAL_for_info_to_NOPTFolderID === 'number' ) ? APPROVAL_for_info_to_NOPTFolderID : parseInt( APPROVAL_for_info_to_NOPTFolderID );
		$scope.settings.APPROVAL_for_Governance_processesTFolderID = ( typeof APPROVAL_for_Governance_processesTFolderID === 'number' ) ? APPROVAL_for_Governance_processesTFolderID : parseInt( APPROVAL_for_Governance_processesTFolderID );
		$scope.settings.APPROVAL_for_MisTFolderID = ( typeof APPROVAL_for_MisTFolderID === 'number' ) ? APPROVAL_for_MisTFolderID : parseInt( APPROVAL_for_MisTFolderID );
		$scope.settings.INFOMiscTFolderID = ( typeof INFOMiscTFolderID === 'number' ) ? INFOMiscTFolderID : parseInt( INFOMiscTFolderID );
		
			
		var newObj = $.extend(true, {}, $scope.settings );
		if( newObj.crossMailingData ) {
			var i = 0, j = 0;
			for( i = newObj.crossMailingData.length - 1; i >= 0; i-- ) {
				var setting = newObj.crossMailingData[i]; 
				if( setting ){
					if( setting['$$hashKey'] ) {
						delete setting['$$hashKey'];
					}
					for( j = setting.stepToData.length - 1; j>=0; j-- ) {
						var setting1 = setting.stepToData[j];
						if( setting1['$$hashKey'] ) {
							delete setting1['$$hashKey'];
						}
					}
				}
			}
		};
		return Promise.resolve( $.ajax({
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpojoc.saveOpComSettings",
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
	$scope.init = function() {
		if( !$scope.isInit ) {
			$scope.isInit = true;
			$scope.modalScope.loading( "Waiting..." );
			return Promise.all([$scope.getSettings(), $scope.getExistSteps()])
			.spread( function( settings, steps ) {
				$scope.modalScope.close();
				$scope.settings = settings;
				$scope.existsSteps = steps;
			} )	
			.caught( function( err ) {
				setTimeout( function() {
					$scope.modalScope.alert( "Error", err.message );
				} );
			} )
			.finally( function() {
				setTimeout( function(){
					$scope.$apply();
				} );
			} )
		}
	};
	
} );