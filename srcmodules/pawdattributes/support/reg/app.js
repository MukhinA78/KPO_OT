var app = angular.module( 'myApp', ['MavAngularDirectives'] );
app.controller('settingsCtrl', function($scope, $timeout ) {
	
	$scope.settings = [{
		initNumber: 1,
		folderID: null,
		folderName:null,
		changed:false
	}];
	$scope.changed = false;
	$scope.key = null;
	$scope.wPopUpWindow = null;
	$scope.eventInterval = null;
	$scope.pageCount = pageCount;
	$scope.countRecords = countRecords;
	$scope.recordsOnPage = 20;
	$scope.currentPage = 1;
	
	$scope.nextPage = function() {
		if( !$scope.changed ){
			if( $scope.currentPage < $scope.pageCount ){
				$scope.currentPage = $scope.currentPage + 1;
				$scope.init();
			}
		} else {
			$scope.modalScope.confirm( "Message", messagesObj.existNotSavedData, "quest")
			.then( function( res ) {
				if( res && $scope.currentPage < $scope.pageCount ){
					$scope.currentPage = $scope.currentPage + 1;
					$scope.init();
				}	
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Message", messagesObj.err.message, "error")
			} )
		}
	};
	
	$scope.prevPage = function() {
		if( !$scope.changed ){
			if( $scope.currentPage > 1 ){
				$scope.currentPage = $scope.currentPage - 1;
				$scope.init();
			}
		} else {
			$scope.modalScope.confirm( "Message", messagesObj.existNotSavedData, "quest")
			.then( function( res ) {
				if( res && $scope.currentPage > 1 ){
					$scope.currentPage = $scope.currentPage - 1;
					$scope.init();
				}	
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Message", messagesObj.err.message, "error")
			} )
		}
	};
	
	$scope.firstPage = function() {
		if( !$scope.changed ){
			if( $scope.currentPage != 1 ){
				$scope.currentPage = 1;
				$scope.init();
			}	
		} else {
			$scope.modalScope.confirm( "Message", messagesObj.existNotSavedData, "quest")
			.then( function( res ) {
				if( res && $scope.currentPage != 1 ){
					$scope.currentPage = 1;
					$scope.init();
				}	
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Message", messagesObj.err.message, "error")
			} )
		}	
		
	};
	
	$scope.lastPage = function() {
		if( !$scope.changed ){
			if( $scope.currentPage != $scope.pageCount ){
				$scope.currentPage = $scope.pageCount;
				$scope.init();
			}
		} else {
			$scope.modalScope.confirm( "Message", messagesObj.existNotSavedData, "quest")
			.then( function( res ) {
				if( res && $scope.currentPage != $scope.pageCount ){
					$scope.currentPage = $scope.pageCount;
					$scope.init();
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Message", messagesObj.err.message, "error")
			} )
		}
	};
	
	$scope.refresh = function() {
		if( !$scope.changed ){
			$scope.init();
			var round = Math.round( ( $scope.countRecords - 1 ) / $scope.recordsOnPage );
			if ( round * $scope.recordsOnPage < ( $scope.countRecords ) ){
				round++;
			}
			$scope.pageCount = round;
			setTimeout( function(){ $scope.$apply(); } );
		} else {
			$scope.modalScope.confirm( "Message", messagesObj.existNotSavedData, "quest")
			.then( function( res ) {
				if( res ) {
					$scope.init();
					var round = Math.round( ( $scope.countRecords - 1 ) / $scope.recordsOnPage );
					if ( round * $scope.recordsOnPage < ( $scope.countRecords ) ){
						round++;
					}
					$scope.pageCount = round;
					setTimeout( function(){ $scope.$apply(); } );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Message", messagesObj.err.message, "error")
			} )
		}
	};
	
	$scope.changeFirstNumber = function( key ) {
		var obj = _.find( $scope.settings, {"$$hashKey":key} );
		if( obj ) {
			obj.changed = true;
			$scope.changed = true;
			setTimeout( function() { $scope.$apply(); } );
		}
	};
	$scope.selectFolderDialog = function( key ) {
		$scope.isError = false;		
		if( !$scope.wPopUpWindow ) {
			$scope.key = key;
			var windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			
			$scope.wPopUpWindow = window.open( urlPrefix + "?func=ll&objAction=targetBrowse&headerLabel=" + messagesObj.RegisterFolderSelect + 
					"&selectScreen=%7B0%7D" + 
					"&formname=settingsForm" + 
					"&fieldprefix=changedField", 
					'', 
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !$scope.eventInterval ) {
				$scope.eventInterval = window.setInterval( function() {
					try {
						if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow .closed ) {
							window.clearInterval( $scope.eventInterval );
							var obj = _.find( $scope.settings, {"$$hashKey":$scope.key} );
							if( obj ) {
								$scope.modalScope.loading( "Waiting...");
								Promise.resolve( jQ.ajax({
									type: "POST",
									url: urlPrefix,
									data: {
										"func"		:	"pawdatrributesadmin.checkRegRulesExists",
										"folderID"		:	document.settingsForm.changedField_ID.value
									}
								}) )
								.then( function( res ){
									if( res.ok && res.data && res.data[0]['countExists'] === 0 ) {
										obj.folderID = document.settingsForm.changedField_ID.value;
										obj.folderName = document.settingsForm.changedField_Path.value;
										obj.changed = true;
										$scope.changed = true;
										setTimeout(function(){ $scope.$apply(); });
									} else {
										throw new Error( res.errMsg );
									}
								} )
								.caught( function( err ) {
									$scope.modalScope.alert( "Error", messagesObj.error + ':' + messagesObj.folderAlreadyExists, "error");
									$scope.isError = true;		
								} )
								.finally( function(){
									setTimeout(function(){ $scope.$apply(); });
									if( !$scope.isError ) {
										$scope.modalScope.close();
									}
								} );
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
	
	$scope.deleteFolder = function( key ) {
		$scope.isError = false;
		var settingItem = _.find( $scope.settings, { "$$hashKey": key } );
		if( settingItem ) {
			$scope.modalScope.confirm( "Message", messagesObj.continuemsg, "quest")
			.then( function( res ) {
				if ( res ) {
					$scope.modalScope.confirm( "Waiting..." );
					Promise.resolve( jQ.ajax({
						type: "POST",
						url: urlPrefix,
						data: {
							"func"		:	"pawdatrributesadmin.deleteRegRulesSettingsRow",
							"folderID"	:	settingItem.folderID
						}
					}) )
					.then( function( res ) {
						if( res.ok ) {
							if( res.data === 1 ) {
								if( $scope.settings.length > 1 ) {
									if( settingItem ) {
										var attributeRow = _.remove( $scope.settings, { "$$hashKey": key } );
										setTimeout( function(){ $scope.$apply(); } );
									}
								} else {
									 var obj = _.find( $scope.settings, {"$$hashKey":key} );
									 if( obj ){
									 	obj.folderID = null;
									 	obj.folderName = null;
									 	obj.initNumber = 1;
									 	setTimeout(function(){ $scope.$apply(); });
									 }
								}
							} else {
								throw new Error( messagesObj.dataWasNotDeleted );
							}
						} else {
							throw new Error( res.errMsg );
						}
					})
					.caught( function( err ) {
						$scope.modalScope.alert( "Error", messagesObj.error + ':' + err.message, "error");
						$scope.isError = true;
					})
					.finally( function(){
						setTimeout(function(){ $scope.$apply(); });
						if( !$scope.isError ) {
							$scope.modalScope.close();
						}
					});
				}
			} )
		}
	};
	
	$scope.selectFolder = function( key ) {
		
		$scope.selectFolderDialog( key );
	};
	
	$scope.addFolder = function() {
		$scope.settings.push( {
			initNumber: 1,
			folderID: 0,
			folderName:'',
			changed:false
		});
		setTimeout(function(){ $scope.$apply(); });
	};
	
	$scope.saveSettings = function(){
		var bufSettings = $.extend(true, {}, $scope.settings ),
			savedSettings = [];
		_.forEach( bufSettings, function( row ) {
			if( row['$$hashKey'] ) {
				delete row['$$hashKey'];
			}
			if ( row['initNumber'] && row['folderID'] && row['changed'] ) {
				row['folderID'] = parseInt( row['folderID'], 10 );
				row['folderName'] = encodeURIComponent( row['folderName'] );
				savedSettings.push( row );
			}
			if( row['changed'] ) {
				delete row['changed'];
			}
		} );
		
		$scope.modalScope.loading( "Waiting...");
		Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"		:	"pawdatrributesadmin.saveRegRulesSettings",
				"data"		:	JSON.stringify( savedSettings )
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				_.forEach( $scope.settings, function( row ) {
					row.changed = false
				} );
				$scope.changed = false;
				$scope.modalScope.alert( "Message", messagesObj.DataSuccessfullySavedXLATEMsg, "message");
			} else {
				throw new Error( res.errMsg );
			}
		})
		.caught( function( err ) {
			$scope.isError = true;
			$scope.modalScope.alert( "Error", messagesObj.error + ':' + err.message, "error");
		})
		.finally( function(){
			setTimeout(function(){ $scope.$apply(); });
		});
	};	
	
	$scope.init = function(){
		$scope.isError = false;
		$scope.modalScope.loading( "Waiting...");
		Promise.resolve( $.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"pawdatrributesadmin.getDataRegNumSettings",
				"currentPage": $scope.currentPage
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.changed = false;
				$scope.settings = res.data;
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			$scope.isError = true;
			setTimeout( function(){ 
				$scope.modalScope.alert( "Error", err.message, "error");
			}, 200 );
		} )
		.finally( function() {
			if( !$scope.isError ) {
				$scope.modalScope.close();
			}
			setTimeout( function(){ $scope.$apply(); } );
		})
	};
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope.init();
		}
	}, 10 );
});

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
					 'height': (newValue.h - 270),
					 'overflow-x': 'hidden',
					 'overflow-y': 'auto'
				 };
			};
		}, true);		
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){ 
			scope.$apply();
		});
	}
});