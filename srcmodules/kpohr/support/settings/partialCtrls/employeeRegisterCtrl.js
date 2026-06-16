app.directive( "addNewPermRowDialog", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			headerText:"@", 
			headerSrc:"@",
			saveSrc:"@",
			imgPrefix:"@",
			eHeight:"@",
			eWidth:"@",
			newRuleName:"@",
			newTemplateDescription:"@",
			docTypes: "=",
			emailTemplates: "=",
			messageScope:"=",
			directiveScope:"="
		},
		template:	"<div class='windowTemplate_block'> " +
					"	<div 	class='windowTemplate_block_content' " +
					"			id='{{::id}}_content' " +
					"			ng-style='modalBlockContent(eHeight, eWidth)'>" +
					"		<div class='windowTemplate_block_header' id='{{::id}}_header'>" +
					"			<table style='height:100%;'>" +
					"				<tr>" +
					"					<td style='width:100%' align='Left' class='popup_block_header_text'>" +
					"						&nbsp;&nbsp;<b>{{headerText}}</b>" +
					"					</td>" +
					"					<td align='right' style='width:100%; padding:0px'>" +
					"						<div class='menuIcon'><img alt='' id='{{::id}}_close' width='16' height='16' src='{{gv.img}}kponotifications/img/icon-close.png' style='margin-right:5px;'/></div>" +
					"					</td>" +
					"				</tr>" +
					"			</table>" +
					"		</div>" +
					"		<div class='windowTemplate_block_page' id='{{::id}}__block_page' ng-style='modalPageContent(eHeight-60, eWidth)'>" +
					"			<br/>" +
					"			<table style='width:100%;'>" +
					"				<tr>" +
					"					<td style='width:150px;padding-left:5px;' align='left'> " +
					"						<b>Classification:</b>" +
					"					</td>" +
					"					<td align='left' style='padding-right:8px;'>" +
					"						<select style='width:100%;'" + 
					"						name='Perm_Classif'" +
					"						ng-model='PermRow.Perm_Classif'" +
					"						ng-options='option.value as option.name for option in existsClassifications'>" +
					"						<option value=''>...</option>" +
					"					</select>" +
					"					</td>" +
					"				</tr>" +
					"				<tr>" +
					"					<td style='width:150px;padding-left:5px;' align='left'>" +
					"						<b>Document type:</b>" +
					"					</td>" +
					"					<td align='left' style='padding-right:10px;'>" +
					"						<select style='width:100%;'" +
					"						name='Perm_DocType'" +
					"						ng-model='PermRow.Perm_DocType'" +
					"						ng-options='option.Attr_RecordID as option.Attr_Type for option in docTypes'>" +
					"						<option value=''>...</option>" +
					"					</select>" +
					"					</td>" +
					"				</tr>" +
					"				<tr>" +
					"					<td style='width:150px;padding-left:5px;' align='left'>" +
					"						<b>Group or role:</b>" +
					"					</td>" +
					"					<td align='left' style='padding-right:10px;'>" +
					"						<live-search-request " +
					"							name-id='UserGroup_Name'" +
					"							record-model='UGRecordModel'" +
					"							live-search-query='query'" +
					"						  	live-search-callback='mySearchCallback( query )'" +
					"						  	live-search-select-callback='mySearchSelectCallback()'" +
					"						  	live-search-item-template='<b><strong>{{::result.UGName}}</strong></b>'" +
					"						  	blocked='false'" +
					"						  	ng-model='PermRow' />" +
					"					</live-search-request>" +
					"					</td>" +
					"				</tr>" +
					"				<tr>" +
					"					<td style='width:150px;padding-left:5px;' align='left'>" +
					"						<b>Permissions:</b>" +
					"					</td>" +
					"					<td align='left' style='padding-right:10px;'>" +
					"						<label>See content:<input type='radio' name='mapPerm' ng-value='readPerms' ng-model='PermRow.Perm_Perm' ng-checked='check(PermRow.Perm_Perm, readPerms)'> </label>" +
					"						<label>Full access:<input type='radio' name='mapPerm' ng-value='writePerms' ng-model='PermRow.Perm_Perm' ng-checked='check(PermRow.Perm_Perm, writePerms)'> </label>" +
					"					</td>" +
					"				</tr>" +
					"			</table>" +
					"		</div>" +
					"		<div class='windowTemplate_block_footer'>" +
					"			<table style='width:100%;height:100%'>" +
					"				<tr>" +
					"					<td align='right' style='padding:0px;'> " +
					"						<input id='{{::id}}_save' type='button' class='button' value='Save'>" +
					"					</td>" +
					"				</tr>" +
					"			</table>" +
					"		</div>" +
					"	</div>" +
					"</div>",
		link: function ( scope, element, attrs, controller ) {
			scope.directiveScope = scope;
			scope.gv = gv_vars;
			scope.existsClassifications = scope.gv.existsClassifications;
			scope.isEdit = false;
			scope.aliaces = [];
			scope.addIcon = "";//scope.$parent.model.icons.addConditionIcon;
			scope.delIcon = "";//scope.$parent.model.icons.delConditionIcon;
			scope.UGRecordModel = {'fieldValue':'UGID', 'fieldName':'UGName'};
			scope.modalPageContent = function(eHeight, eWidth){
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
			
			scope.mySearchSelectCallback = function () {
				
			};
			
			scope.getUsersAndGroups = function( query ) {
				return Promise.resolve( $.ajax({
					type: "POST",
					url	: gv_vars.urlPrefix,
					data: {
						"func"	:	"kpohr.getUsersAndGroups",
						"query" : 	query
					}
				}) )
				.then( function( res ){
					if( res.ok ) {
						return res.data;
					} else {
						return null;
					}
				} );
			};
			
			scope.mySearchCallback = function ( query ) {
				return scope.getUsersAndGroups( query  )
				.then( function( data ) {
					return data;
				} )
			};
			scope.modalBlockContent = function(eHeight, eWidth){
				return {
					'height':eHeight-1,
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			scope.addAliace = function(){
				scope.aliaces.push({"ID":null});
				setTimeout( function() { scope.$apply(); scope.$parent.$apply(); } );
			};
			scope.delAliace = function( id ) {
				_.remove( scope.aliaces, function( a ) {
					return a.ID == id;
				});
				setTimeout( function() { scope.$apply(); scope.$parent.$apply(); } );
			};
			scope.cahngeSingleSend = function(){
				if( scope.isEdit ) {
					scope.$parent.modalScope.loading(scope.$parent.gv_vars.tr.waitingXLATEMsg);
					scope.$parent.model.cahngeSingleSend( scope.$parent.selectedRuleRow.id, scope.newSingleSend )
					.then( function( data ) {
						scope.$parent.modalScope.close();
						return true
					} )
					.caught( function( err ) {
						scope.messageScope.alert("",err.message,"error");
					} )
					.finally( function() {
						setTimeout( function() { scope.$apply(); } );
					} )
				}
			};
			scope.newRule = function() {
				scope.allAliaces = scope.$parent.aliaces;
				scope.isEdit = false;
				scope.headerText = "Add new permission rule";
				$( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeIn( 1 );
				return new Promise( function( resolve, reject ) {
					var dialog	= document.getElementById( scope.id );
					dialog.addEventListener( 'click', function handleButtonClicks( e ) {
						if ( e.target.tagName !== 'IMG' && e.target.tagName !== 'img' ) { return; }
						if ( e.target.id === scope.id.toString() + '_close' ) {
							dialog.removeEventListener( 'click', handleButtonClicks );
							scope.closeWindow();
							resolve( false );
						}
						if ( e.target.id === scope.id.toString() + '_save' ) {
							var ok = true, errMsg = '';
							if( !scope.newRuleName ){
								scope.messageScope.alert("",scope.$parent.gv_vars.tr.nameIsNotFill,"error");
								return;
							};
							if( !scope.newTemplateDescription ){
								scope.messageScope.alert("",scope.$parent.gv_vars.tr.descriptionIsNotFill,"error");
								return;
							};
							dialog.removeEventListener( 'click', handleButtonClicks );
							var i, aliaces = [];
							for( i = 0; i < scope.aliaces.length; i++ ){
								if (aliaces.indexOf(scope.aliaces[i].ID) == -1  && scope.aliaces[i].ID ) {
									 aliaces.push( scope.aliaces[i].ID );
								}
							}
							var ret = { 
								description		:	scope.newTemplateDescription,
								name			:	scope.newRuleName,
								singleSend		:	scope.newSingleSend,
								isActive		:	scope.newIsActive,
								isUnsubscrible			:	scope.newIsUnsubscrible,
								EnableSend				: 	scope.newSendingEnable,
								messageTemplate			:	scope.newMessageTemplate,
								unsubscribleTemplate	:	scope.newUnsubscribleTemplate,
								fieldFrom		:	scope.fieldFrom,
								repeatInterval	:	scope.repeatInterval, 
								isRecipientsNull:	scope.isRecipientsNull,
								aliaces			:	'[' + aliaces.toString() + ']'
							};
							scope.closeWindow();
							resolve( ret );
						}
					} )
				} )
			};
			scope.editRule = function( data ) {
				scope.allAliaces = scope.$parent.aliaces;
				scope.isEdit = true;
				scope.headerText = scope.$parent.gv_vars.tr.editNewRule;
				scope.newRuleName = data.name;
				scope.newTemplateDescription = data.description;
				scope.newSingleSend = data.singleSend;
				scope.newIsActive = data.isActive;
				scope.newIsUnsubscrible = data.isUnsubscrible
				scope.newSendingEnable = data.EnableSend;
				scope.newMessageTemplate = data.messageSend;
				scope.newUnsubscribleTemplate = data.unsubscribleTemplate;
				scope.fieldFrom = data.fieldFrom;
				scope.repeatInterval = scope.repeatInterval;
				scope.isRecipientsNull = data.isRecipientsNull;
				scope.repeatInterval = data.repeatInterval;
				
				scope.aliaces = [];
				if( data.aliaces ){
					var i, aliaces = JSON.parse(data.aliaces);
					for( i = 0; i<aliaces.length; i++){
						if( aliaces[i] ) {
							scope.aliaces.push({"ID":aliaces[i]})
						}
					}
				}
				$( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeIn( 1 );
				return new Promise( function( resolve, reject ) {
					var dialog	= document.getElementById( scope.id );
					dialog.addEventListener( 'click', function handleButtonClicks( e ) {
						if ( e.target.tagName !== 'IMG' && e.target.tagName !== 'img' ) { return; }
						if ( e.target.id === scope.id.toString() + '_close' ) {
							dialog.removeEventListener( 'click', handleButtonClicks );
							scope.closeWindow();
							resolve( false );
							return;
						}
						if ( e.target.id === scope.id.toString() + '_save' ) {
							var ok = true, errMsg = '';
							
							if( !scope.newRuleName ){
								
								scope.messageScope.alert("",scope.$parent.gv_vars.tr.nameIsNotFill,"error");
								return;
							};
							if( !scope.newTemplateDescription ){
								scope.messageScope.alert("",scope.$parent.gv_vars.tr.descriptionIsNotFill,"error");
								return;
							};
							dialog.removeEventListener( 'click', handleButtonClicks );
							var i, aliaces = [];
							for( i = 0; i < scope.aliaces.length; i++ ){
								if (aliaces.indexOf(scope.aliaces[i].ID) == -1 && scope.aliaces[i].ID ) {
									 aliaces.push(scope.aliaces[i].ID);
								}
							}
							var ret = {
								id				:data.id,
								description		:	scope.newTemplateDescription,
								name			:	scope.newRuleName,
								singleSend		:	scope.newSingleSend,
								isActive		:	scope.newIsActive,
								isUnsubscrible	:	scope.newIsUnsubscrible,
								EnableSend		:	scope.newSendingEnable,
								messageTemplate	:	scope.newMessageTemplate,
								unsubscribleTemplate	:	scope.newUnsubscribleTemplate,
								fieldFrom		:	scope.fieldFrom,
								repeatInterval	:	scope.repeatInterval,
								isRecipientsNull:	scope.isRecipientsNull,
								aliaces			:	'[' + aliaces.toString() + ']'
							};
							scope.closeWindow();
							resolve( ret );
						}
					} )
				} )
			};
			scope.closeWindow = function() {
				scope.error = null;
				scope.newRuleName = "";
				scope.newTemplateDescription = "";
				scope.newMessageTemplate = null;
				scope.newUnsubscribleTemplate = null;
				scope.newSingleSend = null;
				scope.newIsActive = null;
				scope.newIsUnsubscrible = null;
				scope.newSendingEnable = null;
				scope.fieldFrom = null;
				scope.repeatInterval = null;
				scope.isRecipientsNull = null;
				scope.aliaces = [];
				angular.element( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeOut( 1 );
			}
			angular.element( document ).ready( function() {
				$( "#" + scope.id + "_content" ).draggable( { handle:".popup_block_header_text" } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
 } ] );

app.controller( 'EmployeeRegisterCtrl', function( $scope, $timeout ) {
	$scope.isInit = false;
	gv_vars.controllerInstances['EmployeeRegisterCtrl'] = $scope;
	$scope.existsClassifications = gv_vars.existsClassifications;
	$scope.existsCategories = gv_vars.existsCategories; 
	$scope.existsWSTypes = gv_vars.existsWSTypes;
	$scope.tr = gv_vars.tr;
	$scope.gv = gv_vars;
	$scope.attrsData = [];
	$scope.modalScope = null;
	$scope.permMapScope = null;
	$scope.readPerms = gv_vars.readPerms;
	$scope.writePerms = gv_vars.writePerms;
	$scope.UGRecordModel = {'fieldValue':'UGID', 'fieldName':'UGName'};
	
	$scope.browseFolder = function( foldername, selectableType ) {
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
				"&formname=employeeSettingsForm" + 
				"&fieldprefix=" + foldername + 
				"&selectScreen={" + selectableType + "}" , //node subtypes, folders only
				"SelectWidget",
				'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
		if ( !$scope.eventInterval ) {
			$scope.eventInterval = window.setInterval( function() {
				try {
					if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow .closed ) {
						window.clearInterval( $scope.eventInterval );
						
						$scope.employeeRegisterSettings[foldername+'_ID'] = (employeeSettingsForm[ foldername + '_ID' ])?employeeSettingsForm[ foldername + '_ID' ].value:null;
						$scope.employeeRegisterSettings[foldername+'_PathSaved'] = (employeeSettingsForm[ foldername + '_Path' ])?employeeSettingsForm[ foldername + '_Path' ].value:null;
					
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
	
	$scope.saveEmployeeRegisterSettings = function(){
		$scope.modalScope.loading( "Waiting..." );
		var newObj = $.extend(true, {}, $scope.employeeRegisterSettings );
		var setting;
		for( i = newObj.PermRows.length - 1; i>=0; i-- ) {
			setting = newObj.PermRows[i]; 
			if( setting ){
				if( setting['$$hashKey'] ) {
					delete setting['$$hashKey'];
				}
			};
		}; 
		for( i = newObj.DocTypes.length - 1; i>=0; i-- ) {
			setting = newObj.DocTypes[i]; 
			if( setting ){
				if( setting['$$hashKey'] ) {
					delete setting['$$hashKey'];
				}
			};
		};
		return Promise.resolve( $.ajax({
			type: "POST",
			url	: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.saveEmployeeRegisterSettings",
				"data" : JSON.stringify( ( newObj )? newObj : [] )
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				setTimeout( function() { 
					$scope.modalScope.alert( "", "Data successfully saved." );
				} );
			} else {
				throw new Error( res.errMsg );
			}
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
	};
	
	$scope.callTestUpdateSeviceButton = function(){
		var url = $("input[name$='e_GetUpdatesService']").val();
		if( !url ){
			$scope.modalScope.alert( "Error", 'Url is undefined.' );
			return
		}
		var login = $("input[name$='e_UserServiceAcountLogin']").val();
		if( !login ){
			$scope.modalScope.alert( "Error", 'Login is undefined.' );
			return
		}
		var password = $("input[name$='e_UserServiceAcountPassword']").val();
		if( !password ){
			$scope.modalScope.alert( "Error", 'Password is undefined.' );
			return
		}
		$("#e_ajaxloader").show();
		$("#e_test_result").html('');
		$scope.modalScope.loading( "Waiting..." );
		$.ajax	({
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				func : 'kpohr.CallTestService',
				url: url,
				login: login,
				password: password
			},
			success: function(response, status, xhr){ 
				$("#e_ajaxloader").hide();
				if( response.ok ) {
					$scope.modalScope.alert( "Message", response.data, "message");
				} else {
					$scope.modalScope.alert( "Error", response.errMsg, "error" );
				}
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
				$scope.modalScope.alert( "Error", msg, "error" );
				$("#e_ajaxloader").hide();
			}
	  	});
		
	};
	
	$scope.callTestSeviceButton = function(serviceUrl){
		var url = $("input[name$='" + serviceUrl + "']").val();
		if( !url ){
			$scope.modalScope.alert( "Error", 'Url is undefined.' );
			return
		}
		var personId = $("input[name$='EmployeeNumberTestValue']").val();
		if( !personId ){
			$scope.modalScope.alert( "Error", '<EmployeeNumber> is undefined.' );
			return
		}
		var login = $("input[name$='e_UserServiceAcountLogin']").val();
		if( !login ){
			$scope.modalScope.alert( "Error", 'Login is undefined.' );
			return
		}
		var password = $("input[name$='e_UserServiceAcountPassword']").val();
		if( !password ){
			$scope.modalScope.alert( "Error", 'Password is undefined.' );
			return
		}
		url = url.replace(/<employeeNumber>/g, personId);
		$("#e_ajaxloader").show();
		$("#e_test_result").html('');
		$.ajax	({
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				func : 'kpohr.CallTestService',
				url: url,
				login: login,
				password: password
			},
			success: function(response, status, xhr){ 
				$("#e_ajaxloader").hide();
				if( response.ok ) {
					$("#e_test_result").html( response.data );
				} else {
					$scope.modalScope.alert( "Error", response.errMsg, "error" );
				}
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
				$scope.modalScope.alert( "Error", msg, "error" );
				$("#e_ajaxloader").hide();
			}
	  	});
	};
	
	$scope.addPermRow = function(){
		$scope.employeeRegisterSettings.PermRows.push(
			{
				'Perm_Classif':null,
				'Perm_DocType':null,
				'Perm_Group':null,
				'Perm_Perm':null,
				'$$hashKey': $scope.employeeRegisterSettings.PermRows.length + 1
			} );
		setTimeout( function(){ 
			$scope.$apply();
		} );
	};
	
	$scope.delRow = function( key ) {
		var row = _.remove( $scope.employeeRegisterSettings.PermRows, { "$$hashKey":key } );
		setTimeout( function(){ 
			$scope.$apply();
		} );
	};
	
	$scope.check = function(a,b) {
		return !!(a == b )
	};
	
	$scope.getEmployeeRegisterSettings = function() {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url	: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.getEmployeeRegisterSettings"
			}
		}) )
		.then( function( res ){
			return res.data;
		} )
	};
	
	$scope.getAttrsOfCategory = function( catId ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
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
	
	$scope.changeCategory = function() {
		$scope.modalScope.loading( "Waiting..." );
		$scope.getAttrsOfCategory( $scope.employeeRegisterSettings.CategoryID )
		.then( function( data ) {
			$scope.attrsData = data;
			return true
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error") 
		} )
		.finally( function() {
			$scope.modalScope.close();
			setTimeout( function(){ 
				$scope.$apply();
			} );
		} )
	};
	
	$scope.getUsersAndGroups = function( query ) {
		return Promise.resolve( $.ajax({
			type: "POST",
			url	: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.getUsersAndGroups",
				"query" : 	query
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				return res.data;
			} else {
				return null;
			}
		} );
	};
	
	$scope.mySearchCallback = function ( key, query ) {
		var row = _.find( $scope.employeeRegisterSettings.PermRows, { "$$hashKey":key } );
		if( row ) {
			
			return $scope.getUsersAndGroups( query  )
			.then( function( data ){
				return data;
			} )
			.finally( function() {
				setTimeout(function(){ $scope.$apply(); });
			} )
		} else {
			throw new Error("Permission row is undefined.");
		}
	};
	
	$scope.mySearchSelectCallback = function ( key, value, name ) {
		
	};
	
	$scope.browseCS = function( foldername ) {
		var windowWidth = 800,
			windowHeight = 600,
			dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
			dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
			screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
			screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
			leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2 ) ) + dualScreenLeft,
			toppos = ( ( screenheight / 2 ) - ( windowHeight / 2 ) ) + dualScreenTop;
		$scope.wPopUpWindow = window.open($scope.gv.urlPrefix + "?func=ll&objAction=targetBrowse" + 
				"&headerLabel=Select workspace" +
				"&formname=employeeSettingsForm" + 
				"&fieldprefix=" + foldername + 
				"&selectScreen={848}" , //node subtypes, folders only
				"SelectWS",
				'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
		if ( !$scope.eventInterval ) {
			$scope.eventInterval = window.setInterval( function() {
				try {
					if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow .closed ) {
						window.clearInterval( $scope.eventInterval );
						
						$scope.employeeRegisterSettings[foldername+'_ID'] = (employeeSettingsForm[ foldername + '_ID' ])?employeeSettingsForm[ foldername + '_ID' ].value:null;
						$scope.employeeRegisterSettings[foldername+'_PathSaved'] = (employeeSettingsForm[ foldername + '_Path' ])?employeeSettingsForm[ foldername + '_Path' ].value:null;
					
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
	
	$scope.init = function() {
		if( !$scope.isInit ) {
			$scope.isInit = true;
			$scope.changed = false;
			$scope.modalScope.loading( "Waiting..." );
			return Promise.all( [ $scope.getEmployeeRegisterSettings()/*, ccc()*/ ] )
			.spread( function( settings/*, ccc*/ ){
				
				$scope.employeeRegisterSettings = settings;
				var i = 0;
				for( i = 0; i<$scope.employeeRegisterSettings.PermRows.length; i++ ) {
					$scope.employeeRegisterSettings.PermRows[i]["$$hashKey"] = i;
				};
				setTimeout( function(){ 
					$scope.$apply();
				} );
				if( $scope.employeeRegisterSettings && $scope.employeeRegisterSettings.CategoryID ) {
					return $scope.getAttrsOfCategory( $scope.employeeRegisterSettings.CategoryID )
					.then( function( data ) {
						$scope.attrsData = data;
						return true
					} )
				} else {
					return null;
				}
			} )	
			.then( function() {
				setTimeout( function(){ 
					$scope.modalScope.close();
				} );
				return null;
			} )
			.caught( function( err ) {
				setTimeout( function() {
					$scope.modalScope.alert( "Error", err.message, "error" )
				} );
			} )
			.finally( function() {
				setTimeout( function(){ 
					$scope.$apply();
				} );
			} )
		}
	};
	
	$scope.showAddPermRowDialog = function(){
		$scope.permMapScope.newRule()
	};
	//$timeout(function() {
	//	$scope.init();
	//});
} );