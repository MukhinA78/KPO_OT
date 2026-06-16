app.controller( 'JOCResolutionsCtrl', function( $scope, $timeout ) {
	$scope.isInit = false;
	gv_vars.controllerInstances['JOCResolutionsCtrl'] = $scope;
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
				"&formname=JOCResolutionForm" +
				"&fieldprefix=" + foldername1 +
				"&selectScreen={" + selectableType + "}" , //node subtypes, folders only
				"SelectWidget",
				'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
		if ( !$scope.eventInterval ) {
			$scope.eventInterval = window.setInterval( function() {
				try {
					if( $scope.wPopUpWindow  == null || $scope.wPopUpWindow.closed ) {
						window.clearInterval( $scope.eventInterval );
						
						$scope.settings[foldername+'ID'] = ( JOCResolutionForm[ foldername1 + '_ID' ] ) ? JOCResolutionForm[ foldername1 + '_ID' ].value : null;
						if( $scope.settings[foldername+'ID'] ) {
							$scope.settings[foldername1+'_PathSaved'] = ( JOCResolutionForm[ foldername1 + '_Path' ] ) ? JOCResolutionForm[ foldername1 + '_Path' ].value : null;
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
				"func"	:	"kpojoc.GetJOCResolutionsSettings"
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
				"func"	:	"kpojoc.GetJOCResolutionsExistSteps"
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
				'mapID'	:	$scope.settings.resolutionMapID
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
		var mainResolutionFolderID = ( $scope.settings.mainResolutionFolderID ) ? $scope.settings.mainResolutionFolderID : 0,
			tempForDraftFolderID = ( $scope.settings.tempForDraftFolderID ) ? $scope.settings.tempForDraftFolderID : 0,
			tempForExecutedFolderID = ( $scope.settings.tempForExecutedFolderID ) ? $scope.settings.tempForExecutedFolderID : 0,
			yearTemplateFolderID = ( $scope.settings.yearTemplateFolderID ) ? $scope.settings.yearTemplateFolderID : 0,
			resolutionTemplateFolderID = ( $scope.settings.resolutionTemplateFolderID ) ? $scope.settings.resolutionTemplateFolderID : 0;
		$scope.settings.mainResolutionFolderID = ( typeof mainResolutionFolderID === 'number' ) ? mainResolutionFolderID : parseInt( mainResolutionFolderID );
		$scope.settings.tempForDraftFolderID = ( typeof tempForDraftFolderID === 'number' ) ? tempForDraftFolderID : parseInt( tempForDraftFolderID );
		$scope.settings.tempForExecutedFolderID = ( typeof tempForExecutedFolderID === 'number' ) ? tempForExecutedFolderID : parseInt( tempForExecutedFolderID );
		$scope.settings.yearTemplateFolderID = ( typeof yearTemplateFolderID === 'number' ) ? yearTemplateFolderID : parseInt( yearTemplateFolderID );
		$scope.settings.resolutionTemplateFolderID = ( typeof resolutionTemplateFolderID === 'number' ) ? resolutionTemplateFolderID : parseInt( resolutionTemplateFolderID );
		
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
				"func"	:	"kpojoc.saveJOCSettings",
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
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope.init();
		}
	}, 10 );
} );