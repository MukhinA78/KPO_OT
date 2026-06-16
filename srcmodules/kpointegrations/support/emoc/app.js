var app = angular.module('emocApp', ['MavAngularDirectives']);
app.makeMask = function ( nMask, mask ) {	
	var outMask = {};
	var n;
	for ( n = 0; n <= ( nMask - 1 ); n++ ){
		if ( ( mask & 1 ) != 0 ) {
			outMask[  n.toString() ] = true;
		}	
		mask = mask >> 1;
	}
	return outMask;
};

app.crackMask = function( m ) {
	var	mask = 0;
	_.forIn( m, function( val, key ) {
		if( val ){
			mask = mask | ( 1 << key );
		}
	});
	if ( mask == 0 ) {
		return { 'ok' : false, 'mask' : mask };
	} else {
		return { 'ok' : true, 'mask' : mask };
	}
};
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
					 'height': ( newValue.h - 300 ),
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
app.controller( 'mainCtrl', function( $scope, $timeout ) {
	
	$scope.tr = translates;
	$scope.settings = {};
	$scope.wPopUpWindow = null;
	$scope.existsCategories = gvars.existsCategories;
	$scope.existsClassifications = gvars.existsClassifications;
	
	$scope.getAttrsOfCategory = function( catId ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gvars.url,
			data: {
				"func"	:	"sscommon.getAttrsOfCategory",
				'CatID'	:	catId
			}
		} ) )
		.then( function( res ) {
			if( res.OK ) {
				var attrsList = res.value;
				return attrsList;
			} else {
				throw new Error( res.errMsg );
			}
		} )
	};
	
	$scope.changeCategory = function( key, changeField ) {
		$scope.modalScope.loading( "Waiting..." );
		return $scope.getAttrsOfCategory( $scope.settings[key].CategoryID )
		.then( function( data ) {
			$scope.settings[key].AttrsInCategory = data;
			$scope.modalScope.close();
			return true;
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
		.finally( function() {			
			setTimeout( function(){ $scope.$apply(); } );
		} )		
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
			
			$scope.wPopUpWindow = window.open( gvars.url + "?func=ll&objAction=targetBrowse&headerLabel=" + translates.personsFolder + 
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
	$scope.doSaveAgentSettings = function( d, h, m ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gvars.url,
			data: {
				"func"		:	"sscommon.saveAgentSchedule",
				'agentID'	:	9017,
				'userID'	:	1000,
				'agentName'	:	'KPOINTEGRATIONSEmocSinchronisationAgent',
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
				"func"	:	"kpointegration.runSynchronizationEmocAgent"
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert( "Message", $scope.tr.agentRunSuccess, "message");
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
			//$scope.modalScope.loading( "Waiting..." );
			// delete  incorrect data
			// if into table "templates" exist partialy fill rows, then them do not save.
			var item,i;
			
			var newObj = $.extend( true, {}, $scope.settings );
			
			if( newObj && newObj.CompleteNumber && newObj.CompleteNumber.AttrsInCategory ) {
				delete( newObj.CompleteNumber.AttrsInCategory );
			}
			if( newObj && newObj.DocumentType && newObj.DocumentType.AttrsInCategory ) {
				delete( newObj.DocumentType.AttrsInCategory );
			}
			if( newObj && newObj.existsCategories ) {
				delete( newObj.existsCategories );
			}	
			if( newObj && newObj.existsClassifications ) {
				delete( newObj.existsClassifications );
			}	
			
			if( newObj.DMask ) {
				newObj.DMask = app.crackMask( newObj.DMask ).mask;
			}
			if( newObj.HMask ) {
				newObj.HMask = app.crackMask( newObj.HMask ).mask;
			}
			if( newObj.MMask ) {
				newObj.MMask = app.crackMask( newObj.MMask ).mask;
			}
			
			newObj.emocTemplateFolderID = ( newObj.emocTemplateFolderID )? parseInt( newObj.emocTemplateFolderID ):0;
			newObj.emocLinkedDocumentsFolderID = ( newObj.emocLinkedDocumentsFolderID )? parseInt( newObj.emocLinkedDocumentsFolderID ):0;
			return $scope.doSaveAgentSettings( newObj.DMask, newObj.HMask, newObj.MMask )
			.then( function( res ){
				if( res.ok ) {
					return Promise.resolve( $.ajax( {
						type: "POST",
						url: gvars.url,
						data: {
							"func"	:	"kpointegration.saveEmocAgentSettings",
							"data"	:	JSON.stringify( newObj )
						}
					} ) )
					.then( function( res ){
						if( res.ok ) {
							$scope.modalScope.alert( "Message", translates.successfullySaved, "message");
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
	$scope.init = function() {
		
		$scope.settings = gvars.settings;
		
		$scope.settings.emocLinkedDocumentsFolderID = ( $scope.settings.emocLinkedDocumentsFolderID ) ? $scope.settings.emocLinkedDocumentsFolderID : null;
		$scope.settings.emocLinkedDocumentsFolderName = ( $scope.settings.emocLinkedDocumentsFolderName ) ? $scope.settings.emocLinkedDocumentsFolderName : null;
		
		$scope.settings.emocTemplateFolderID = ( $scope.settings.emocTemplateFolderID ) ? $scope.settings.emocTemplateFolderID : null;
		$scope.settings.emocTemplateFolderName = ( $scope.settings.emocTemplateFolderName ) ? $scope.settings.emocTemplateFolderName : null;
		
		$scope.settings.tableName = ( $scope.settings.tableName ) ? $scope.settings.tableName : null;
		$scope.settings.locationColumn = ( $scope.settings.locationColumn ) ? $scope.settings.locationColumn : null;
		$scope.settings.completeNumberColumn = ( $scope.settings.completeNumberColumn ) ? $scope.settings.completeNumberColumn : null;
		
		$scope.settings.DMask = ( gvars.settings && gvars.settings.DMask ) ? app.makeMask( 7, gvars.settings.DMask ) : app.makeMask( 7, 0 ),
		$scope.settings.HMask = ( gvars.settings && gvars.settings.HMask ) ? app.makeMask( 24, gvars.settings.HMask ) : app.makeMask( 24, 0 ),
		$scope.settings.MMask = ( gvars.settings && gvars.settings.MMask ) ? app.makeMask( 12, gvars.settings.MMask ) : app.makeMask( 12, 0 )
		$scope.settings.CompleteNumber = ( $scope.settings.CompleteNumber ) ? $scope.settings.CompleteNumber : { "CategoryID":null,"AttributeID":null };
		$scope.settings.DocumentType = ( $scope.settings.DocumentType ) ? $scope.settings.DocumentType : { "CategoryID":null,"AttributeID":null };		
		
		$scope.modalScope.loading( "Waiting..." );
		return Promise.all( [	$scope.getAttrsOfCategory( $scope.settings.CompleteNumber.CategoryID ), 
								$scope.getAttrsOfCategory( $scope.settings.DocumentType.CategoryID ) ] )
		.spread( function( CompleteNumberCategories, DocumentTypeCategories ) {
			$scope.settings.CompleteNumber.AttrsInCategory = CompleteNumberCategories;
			$scope.settings.DocumentType.AttrsInCategory = DocumentTypeCategories;
		} )
		.then( function() {
			$scope.modalScope.close();
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
		.finally( function() {
			setTimeout( function() { $scope.$apply(); } );
		} )
	};
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope.init();
		}
	}, 10 );
} )
