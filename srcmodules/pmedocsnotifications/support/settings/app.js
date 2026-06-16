var app = angular.module('notificationsApp', ['MavAngularDirectives']);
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
		return { 'ok': false, 'mask':mask };
	} else {
		return { 'ok': true, 'mask':mask };
	}
};
app.controller('agentNotificationsCtrl', function( $scope, $timeout ) {
	$scope.DMask = null;
	$scope.HMask = null;
	$scope.MMask = null;
	$scope.tr = tr;
	$scope.categoriesList = categoriesList;
	$scope.emailTemplatesData = emailTemplatesData;
	$scope.ReminderToKPOAttributeList = [];
	$scope.ReminderToPublicAttributeList = [];
	$scope.RevisionDeadlineKPOAttributeList = [];
	$scope.RevisionDeadlinePublicAttributeList = [];
	$scope.IssueDateKPOAttributeList = [];
	$scope.IssueDatePublicAttributeList = [];
	$scope.wPopUpWindow = null;
	$scope.eventInterval = null;
	$scope.dateFrom = "";
	$scope.extData = {
		isActive: false,		
		sendCopyTo:'',
		cs_urlPrefix:'',
		isTest:	false,
		isTestDisabled:true,
		testUsers: [ {
			id: null,
			name: null,
		} ],	
		attrDefData: {
			ReminderToKPO: {
				category: null,
				attribute: null
			},
			ReminderToPublic: {
				category: null,
				attribute: null
			},
			RevisionDeadlineKPO: {
				category: null,
				attribute: null
			},
			RevisionDeadlinePublic: {
				category: null,
				attribute: null
			},
			IssueDateKPO: {
				category: null,
				attribute: null
			},
			IssueDatePublic: {
				category: null,
				attribute: null
			}
		}
	};
	
	$scope.getAttrsOfCategory = function( catId ) {
		return Promise.resolve( $.ajax({
			type: "POST",				
			url: urlPrefix,
			data: {
				"func"		:	"sscommon.getAttrsOfCategory",
				'CatID'	:	catId
			}
		}) )
		.then( function( res ){
			if( res.OK ) {
				var attrsList = res.value;
				return attrsList;
			} else {
				throw new Error( res.errMsg );
			}
		} )
	};
	
	$scope.categoryChange = function( prefix, catId ) {
		$scope.modalScope.loading( "Waiting..." );
		return $scope.getAttrsOfCategory( catId )
		.then( function( res ){
			res =_.sortByAll(res, ['DisplayName']);
			$scope[prefix + "AttributeList"] = res;
			$scope.extData.attrDefData[prefix].attribute = null;
			$scope.modalScope.close();
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
		.finally( function(){
			setTimeout(function(){ $scope.$apply(); });
		} );
	};
	
	$scope.doSaveExtAgentSettings = function() {
		return Promise.resolve( $.ajax({
			type: "POST",				
			url: urlPrefix,
			data: {
				'func'		:	"pmenotif.saveExtendetAgentData",
				'data'		:	JSON.stringify( $scope.extData )
			}
		}) )
		.then( function( res ){
			return res
		} )
	};
	
	$scope.doSaveAgentSettings = function( d, h, m ) {
		return Promise.resolve( $.ajax( {
			type: "POST",				
			url: urlPrefix,
			data: {
				"func"		:	"sscommon.saveAgentSchedule",
				'agentID'	:	9080,
				'userID'	:	1000,
				'agentName'	:	'pmedocsnotificationsagent',
				'dayMask'	:	d,
				'hourMask'	:	h,
				'minuteMask':	m,
				'enabled'	:	( $scope.extData.isActive )?1:0
			}
		}) )
		.then( function( res ){
			return res;
		} )
	};
	
	$scope.saveSettings = function() {		
		var d = app.crackMask( $scope.DMask );
		var h = app.crackMask( $scope.HMask );
		var	m = app.crackMask( $scope.MMask );
		$scope.isError = false
		if ( d.ok && h.ok && m.ok ) {
			$scope.modalScope.loading( "Waiting..." );
			return $scope.doSaveAgentSettings( d.mask, h.mask, m.mask )
			.then( function( res ){
				if( res.ok ) {				
					return $scope.doSaveExtAgentSettings()
					.then( function( res ){
						if( res.ok ) {
							$scope.modalScope.alert( "Message",$scope.tr.dataSuccessfullySaved, "message") 
						} else {
							throw new Error( res.errMsg );
						}
					} );
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error") 
			} )
			.finally( function(){
				setTimeout(function(){ $scope.$apply(); });				
			} );
		} else {	
			$scope.modalScope.alert( "Error", $scope.tr.badAgentConf, "error") 
		}
	};
	
	$scope.getSchedule = function() {
		return Promise.resolve( $.ajax({
			type: "POST",				
			url: urlPrefix,
			data: {
				'func'		:	'pmenotif.getAgentDataSchedule',
				'agentID'	:	9080,
				'userID'	:	1000,
				'agentName'	:	'pmedocsnotificationsagent',
			}
		}) )
		.then( function( res ){
			return res; 
		})
	};
	
	$scope.getNotificationsExtSettings = function() {
		return Promise.resolve( $.ajax({
			type: "POST",				
			url: urlPrefix,
			data: {
				'func'		:	'pmenotif.getNotificationsExtSettings'
			}
		}) )
		.then( function( res ){
			return res; 
		})
	};
	
	$scope.runAgent = function() {
		$scope.modalScope.loading( "Waiting..." );
		return Promise.resolve( $.ajax({
			type: "POST",				
			url: urlPrefix,
			data: {
				'func'		:	'pmenotif.SendNotificationsNow'
			}
		}) )
		.then( function( res ){
			$scope.modalScope.alert( "Message", $scope.tr.AgentStarted, "message")
		})
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error") 
		})
		.finally( function(){
			setTimeout(function(){ $scope.$apply(); });
		} );
	};
	
	$scope.deleteTestUser = function( key ) {
		var obj = _.find( $scope.extData['testUsers'], { "$$hashKey" : key } );
		if( obj ) {
			_.remove( $scope.extData['testUsers'], { "$$hashKey" : key } );
			if( $scope.extData['testUsers'].length <= 0 ) {
				$scope.extData.isTestDisabled = true;
				$scope.extData.isTest = false;
			}
			setTimeout( function() { $scope.$apply(); } );
		}
	};
	
	$scope.selectTestUser = function( key ) {
		if( !$scope.wPopUpWindow ) {			
			var windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			
			$scope.wPopUpWindow = window.open( urlPrefix + "?func=user.SelectUserDlg&DisplayUserName&title=" + tr.SelectUser + 
					"&NoGroups=TRUE" + 
					"&formname=settingsForm" + 
					"&fieldprefix=newUser", 
					'', 
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !$scope.eventInterval ) {
				$scope.eventInterval = window.setInterval( function() {
					try {
						if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow.closed ) {
							window.clearInterval( $scope.eventInterval );
							var obj = _.find( $scope.extData['testUsers'], { "$$hashKey" : key } );
			                if( obj ) {
			                	var	val		=	$("#newUser_ID").val(),
			                		name	=	$("#newUser_Name").val();
								obj["id"] = val;
			                	obj["name"] = name;
			                	$("#newUser_ID").val( null );
		                		$("#newUser_Name").val( null );
			                	setTimeout(function(){ $scope.$apply(); });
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
	};
	
	$scope.addUserForTest = function() {
		if( !$scope.extData['testUsers'] ) {
			$scope.extData['testUsers'] = [];
		}			
		$scope.extData['testUsers'].push( {
			id: null,
			name: null,
		} );
		$scope.extData.isTestDisabled = false;
		setTimeout(function(){ $scope.$apply(); });
	};
	
	$scope.initial = function() {
		$scope.isError= false;
		$scope.modalScope.loading( "Waiting..." );
		return $scope.getSchedule()
		.then( function( res ) {
			if( res.schedule ) {
				$scope.DMask = app.makeMask( 7, res.schedule.DayMask );
				$scope.HMask = app.makeMask( 24, res.schedule.HourMask );
				$scope.MMask = app.makeMask( 12, res.schedule.MinuteMask );	
				return $scope.getNotificationsExtSettings()
				.then( function( extRes ) {
					if( extRes.ok ) {
						$scope.extData = extRes.extData;
						if( extRes.extData.testUsers.length > 0 ) {
							$scope.extData.isTestDisabled = false;							
						} else {
							$scope.extData.isTestDisabled = true;
							$scope.extData.isTest = false;
						}					
						return Promise.map( Object.keys( extRes.extData.attrDefData ), function( el ) {
							return $scope.getAttrsOfCategory(  extRes.extData.attrDefData[el].category )
							.then( function( attrs ) {
								$scope[ el + 'AttributeList' ] = attrs;
							} )
						} )
					} else {
						throw new Error( extRes.errMsg );
					}
				} )
			} else {
				throw new Error('Error get agent settings.')
			}
		} )
		.caught( function( err ) {
			$scope.isError= true;
			$scope.modalScope.alert( "Error", err.message, "error") 
		})
		.finally( function(){
			setTimeout(function(){ $scope.$apply(); });
			if( !$scope.isError ) {
				$scope.modalScope.close();
			}
		} );
	};
	
	$scope.clearDate = function() {
		$scope.dateFrom = null;
		setTimeout(function(){ $scope.$apply(); });
	};
	
	$scope.forcedSend = function() {
		if( $scope.dateFrom ) {
			$scope.modalScope.confirm( "Warning", $scope.tr.areYouShure, "quest" )
			.then( function( go ) {
				if( go ) {
					$scope.modalScope.loading( "Waiting..." );
					return Promise.resolve( $.ajax({
						type: "POST",				
						url: urlPrefix,
						data: {
							'func'		:	'pmenotif.forcedSendNotificationsNow',
							'initialDate': 	$scope.dateFrom
						}
					}) )
					.then( function( res ){
						$scope.modalScope.alert( "Message", $scope.tr.AgentStarted, "message" );
					})
					.caught( function( err ) {
						$scope.modalScope.alert( "Error", err.message, "error" );
					})
					.finally( function(){
						setTimeout( function(){ $scope.$apply(); } );
					} );
				}
			} )			
		} else {
			$scope.modalScope.alert( "Error", $scope.tr.MissingStartDate, "error" );
		}
	};
	
	$( "#DateFromSelector" ).datepicker({ 
		dateFormat: 'yy-mm-dd',  
		timeFormat: 'hh:mm',
		changeYear: true,
		changeMonth: true,
		showButtonPanel: true,
		monthNamesShort:tr.caledar.monthNamesShort,
		monthNames:tr.caledar.monthNames,
		dayNamesMin:tr.caledar.dayNamesMin,
		dayNamesShort:tr.caledar.dayNamesShort,
		dayNames: tr.caledar.dayNames,
		prevText: tr.caledar.prevText,
		nextText: tr.caledar.nextText,
		closeText: tr.caledar.closeText,
		currentText:tr.caledar.nowText, 
		timeText: tr.caledar.timeText, 
		hourText: tr.caledar.hourText,
		minuteText: tr.caledar.minuteText,
		onSelect: function(dateText, inst) { 
			$scope.dateFrom = dateText;//moment( dateText, 'DD.MM.YYYY, h:mm:ss' ).format('YYYY-MM-DD h:mm:ss');
			 $(this).datetimepicker('hide');
		},
		onChangeMonthYear: function(dateText, inst) { 
			$scope.dateFrom = $( "#DateFromSelector" ).val();
		}
	});	
	$timeout(function() {
    	$scope.initial();
    });
})
