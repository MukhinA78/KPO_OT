angular.module( "Upload", ["ng"] )
.directive( "uploadFile", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			imgPrefix:"@",
			headerText:"@", 
			extension:"@",
			nameValidator:"@",
			serverFunc:"@",
			messageScope:"=",
			directiveScope:"="
		},
		templateUrl:	"../img/kpofin/ProcessInvoices/templates/uploadFile.html",
		require: "ngModel",
		link: function ( scope, element, attrs, controller ) {
			
			scope.eHeight = 115;
			scope.eWidth = 600;
			scope.uploadDisabled = true;
			scope.directiveScope = scope;
			element.ready(function() {
				scope.fileElement = document.getElementById("uploadBtn_" + scope.id );
				scope.viewElement = document.getElementById("uploadFile_" + scope.id );
				scope.fileElement.onchange = function () {
					scope.viewElement.value = this.value.replace("C:\\fakepath\\", "");
				};
			});
			scope.modalPageContent = function(eHeight, eWidth){
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
			scope.validate = function(){
				var file = scope.fileElement.files[0];
				
				//if (file && file.name.match( scope.nameValidator )){
					scope.uploadDisabled = false;
					return true;
				//} else {
				//	scope.modalScope.alert("", gv_vars.tr.TheFileNameDoesNotMatchTheTemplate, "message");
				//	scope.fileElement.value = "";
				//	scope.viewElement.value = "";
				//	scope.uploadDisabled = false;
				//	return false;
				//}
			};
			scope.modalBlockContent = function(eHeight, eWidth){
				return {
					'height':eHeight-1,
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			
			scope.show = function( hTxt, sessionID, registrationNumber ) {
				scope.headerText = hTxt;
				scope.sessionID = sessionID;
				scope.registrationNumber = registrationNumber;
				$( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );	
				//scope.modalScope.loading( "Please wait." );
				//scope.modalScope.close();
				var dialog	= document.getElementById( scope.id + "_content" );
				var uploadButton	= dialog.querySelector('input#' + scope.id + '_UploadButton');
				var cancelButton = dialog.querySelector('input#' + scope.id + '_CancelButton');
				var cancelImg = dialog.querySelector('img#' + scope.id + '_close');
				return new Promise( function( resolve, reject ) {
					scope.eventInterval = window.setInterval( function() {
						if( $("#uploadBtn_" + scope.id ).val() != "" ) {
							scope.uploadDisabled = false;
							window.clearInterval( scope.eventInterval );
							scope.eventInterval = null;
							$timeout(function() {
								scope.$apply();
							});
						}
					}, 300 );
					dialog.addEventListener( 'click', function handleButtonClicks( e ) {
						if (	e.target.tagName !== 'IMG' && e.target.tagName !== 'img' &&
								e.target.tagName !== 'INPUT' && e.target.tagName !== 'input' &&
								e.target.id !== "uploadFile_" + scope.id &&
								e.target.id !== "uploadBtn_" + scope.id
							) {
							return;
						};
						if (	e.target.id == "uploadFile_" + scope.id	) {
							document.getElementById("uploadBtn_" + scope.id).click();
							return;
						};
						if (	e.target.id == "uploadBtn_" + scope.id
							) {
							return; 
						};
						if ( e.target.id == scope.id + '_UploadButton' ) {
							dialog.removeEventListener('click', handleButtonClicks, false);
							return resolve( scope.upload() );
						} else {
							scope.closeWindow();
							dialog.removeEventListener('click', handleButtonClicks, false);
							return resolve( { "ok":true, "data": null } );
						};
					});
				});
			};
			scope.closeWindow = function() {
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
				if( scope.fileElement.files.length > 0 ){
					scope.fileElement.value = "";
					scope.viewElement.value = "";
					scope.uploadDisabled = true;
				}
				if( scope.eventInterval ){
					window.clearInterval( scope.eventInterval );
				}
			};
			scope.upload = function(){
				scope.modalScope.loading( "Waiting...");
				var formData = new FormData();
				formData.append("func", scope.serverFunc );
				formData.append( "file", scope.fileElement.files[0] );
				formData.append( "sessionID", scope.sessionID );
				formData.append( "RegNum", scope.registrationNumber );
				return Promise.resolve( $.ajax({
					type: "POST",
					url: gv_vars.urlPrefix,
					processData: false,
					contentType: false,
					data: formData
				}) )
				.then( function( res ){
					if( res.ok ) {
						scope.closeWindow();
					}
					scope.modalScope.close();
					return res;
				} )
			};
			angular.element( document ).ready( function() {
				$( '#' + scope.id + '_content' ).draggable( { handle:'.popup_block_header_text' } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
} ] );