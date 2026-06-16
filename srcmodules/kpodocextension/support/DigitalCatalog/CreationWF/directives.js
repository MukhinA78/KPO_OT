var ___mod = angular.module( "Directives", ["ng"] );

function getfileUploadObj( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			imgPrefix:"@",
			headerText:"@",
			callbackFunc:"@",
			headerSrc:"@",
			extension:"@",
			nameValidator:"@",
			serverFunc:"@",
			messageScope:"=",
			directiveScope:"="
		},
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/uploadFile.html",
		require: "ngModel",
		link: function ( scope, element, attrs, controller ) {
			
			scope.scopetopOffSet = 0;
			scope.eHeight = 115;
			scope.eWidth = 600;
			scope.uploadDisabled = true;
			scope.directiveScope = scope;
			
			element.ready( function() {
				scope.fileElement = document.getElementById("uploadBtn_" + scope.id );
				scope.viewElement = document.getElementById("uploadFile_" + scope.id );
				scope.fileElement.onchange = function () {
					scope.viewElement.value = this.value.replace("C:\\fakepath\\", "");
				};
				
				scope.fileElement.addEventListener( "change", function() {
					// Check that the file extension is supported.
					// If not, clear the input.
					var hasInvalidFiles = false;
					scope.uploadDisabled = false;
					for (var i = 0; i < this.files.length; i++) {
						var file = this.files[ i ];
						if ( !file.name.toLowerCase().endsWith( scope.extension.toLowerCase() ) ) {
							hasInvalidFiles = true;
						}
					}
					if( hasInvalidFiles ) {
						
						scope.uploadDisabled = true;
						scope.modalScope.alert( "", "Unsupported file has been selected.", "warning" );
						scope.fileElement.value = "";
						scope.viewElement.value = "";
					}
					$timeout( () => scope.$apply(), 10 );
				} );
			} );
			
			scope.modalPageContent = function(eHeight, eWidth){
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
			
			scope.validate = function(){
				var file = scope.fileElement.files[ 0 ];
				
				if (file && file.name.match( scope.nameValidator ) ) {
					scope.uploadDisabled = false;
					return true;
				} else {
					scope.modalScope.alert( "", gv_vars.tr.TheFileNameDoesNotMatchTheTemplate, "message" );
					scope.fileElement.value = "";
					scope.viewElement.value = "";
					scope.uploadDisabled = false;
					return false;
				}
			};
			
			scope.modalBlockContent = function( eHeight, eWidth ) {
				
				return {
					'height':eHeight-1,
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			
			scope.modalDDMBlockContent = function( eHeight, eWidth ) {
				return {
					'height':'auto',
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			
			scope.show = function( hTxt, parentNodeId, fileName) {
				scope.parentNodeId = parentNodeId;
				scope.headerText = hTxt + " ( " + fileName + " )";
				scope.fileName = fileName;
				scope.isShow = true;
				scope.reurnData = null;
				scope.uploadDisabled = true;
				$( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );	
				scope.dialog	= document.getElementById( scope.id + "_content" );
				return new Promise( function( resolve, reject ) {
					
					scope.eventInterval = window.setInterval( function() {
						if( !scope.isShow ) {
							
							angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
							window.clearInterval( scope.eventInterval );
							scope.eventInterval = null;
							$timeout( () => scope.$apply(), 10 );
							return resolve( scope.reurnData );
						}
					}, 300 );
				} );
			};
			
			scope.choseFile = function() {
				scope.fileElement.click();
			};
			
			scope.closeWindow = function() {
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
				if( scope.fileElement.files.length > 0 ){
					
					scope.fileElement.value = "";
					scope.viewElement.value = "";
				}
				scope.uploadPhase = 0;
				scope.isShow = false;
				scope.uploadDisabled = true;
			};
			
			scope.upload = function(){
				scope.modalScope.loading( "Please wait." );
				var formData = new FormData();
				formData.append( "func", scope.serverFunc );
				formData.append( "file", scope.fileElement.files[0] );
				formData.append( "parentID", scope.parentNodeId );
				formData.append( "uploadedFileName", scope.fileName );
				formData.append( "callbackFunc", scope.callbackFunc );
				return Promise.resolve( $.ajax({
					type: "POST",
					url: gv.urlPrefix,
					processData: false,
					contentType: false,
					data: formData
				}) )
				.then( function( res ){
					if( res.ok ) {
						scope.reurnData = res;
						scope.closeWindow();
					} else {
						scope.closeWindow();
						scope.modalScope.close();
						throw new Error( res.errMsg )
					}
					scope.modalScope.close();
					return;
				} )
			};
			angular.element( document ).ready( function() {
				$( '#' + scope.id + '_content' ).draggable( { handle:'.popup_block_header_text' } );
				scope.marginTop		=	-1 * scope.eHeight/2 - scope.scopetopOffSet;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
};
___mod.directive('maincontent', function ($window) {
	return function (scope, element) {
		var w = angular.element($window);
		scope.min_mainw = 450;
		scope.getWindowDimensions = function () {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		
		scope.setGridDemension = function ( count ) {
			if( scope.newWindowDemValue && scope.newWindowDemValue.h ) {
				let h = scope.newWindowDemValue.h - 360 + 17;
				if( count * 35 > h ) {
					return {
						'height': h
					};
				}
			}
		};
		scope.styleShow = function () {
			
			return {
				'display': 'block'
			};
		};
		scope.styleHide = function () {
			
			return {
				'display': 'none'
			};
		};
		scope.style = function () {
			if( scope.newWindowDemValue && scope.newWindowDemValue.h )
			return {
				'width': '100%',
				'max-width': scope.windowWidth-10,
				'height': ( scope.newWindowDemValue.h - 360 + 2 )
			};
		};
		scope.style2 = function () {
			if( scope.newWindowDemValue && scope.newWindowDemValue.h )
			return {
				'width': '100%',
				'max-width': scope.windowWidth-10,
				'height': ( scope.newWindowDemValue.h - 200 + 2 - 20 )
			};
		};
		scope.stylefull = function () {
			
			return {
				'width': scope.windowWidth - 40,
				'min-width': scope.min_mainw
			};
		};
		scope.stylewh = function ( w, h ) {
			
			return {
				'width': (w)?scope.mainw - w : scope.mainw,
				'min-width': (w)?scope.min_mainw - w : scope.min_mainw,
				'height': h
			};
		};
		scope.stylew = function ( w ) {
			
			return {
				'width': (w)?scope.mainw - w : scope.mainw,
				'min-width': (w)?scope.min_mainw - w : scope.min_mainw
			};
		};
		scope.stylewhabs = function ( w, h ) {
			
			return {
				'width': (w)?scope.mainw - w : scope.mainw,
				'min-width': (w)?scope.min_mainw - w : scope.min_mainw,
				'height': '100%'
			};
		};
		scope.leftPanel = function () {
			if( scope.newWindowDemValue && scope.newWindowDemValue.h )
			return {
				'display':'block',
				'overflow': 'auto',
				'overflow-x': 'hidden',
				'min-width':0,
				'height': ( scope.newWindowDemValue.h - 360 - 2/*border*/ - 42/*footer*/ )
			};
		};
		scope.leftPanel2 = function () {
			if( scope.newWindowDemValue && scope.newWindowDemValue.h )
			return {
				'display':'block',
				'overflow-y': 'hidden',
				'overflow-x': 'auto',
				'min-width':0,
				'height': ( scope.newWindowDemValue.h - 200 - 2/*border*/- 42/*footer*/ - 20 )
			};
		};
		
		scope.leftPanel3 = function () {
			
			if( scope.newWindowDemValue && scope.newWindowDemValue.h )
			return {
				'display':'block',
				'overflow-y': 'hidden',
				'overflow-x': 'auto',
				'min-width':0,
				'height': ( scope.newWindowDemValue.h - 200 - 2/*border*/- 42/*footer*/ + 24 - 45 ),
				'border-bottom': '0px'
			};
		};
		
		scope.comentsPanel = function () {
			
			if( scope.newWindowDemValue && scope.newWindowDemValue.h )
			return {
				'display':'block',
				'overflow-y': 'hidden',
				'overflow-x': 'hidden',
				'min-width':0,
				'height': ( scope.newWindowDemValue.h - 200 - 2/*border*/- 42/*footer*/ + 24 - 44  ),
				'overflow-y': 'scroll',
				'overflow-y': 'auto'
			};
		};
		scope.comentsPanelTable = function () {
			if( scope.newWindowDemValue && scope.newWindowDemValue.h )
			return {
				'margin':0,
				'padding':0,
				'height': ( scope.newWindowDemValue.h - 200 - 2/*border*/- 42/*footer*/ - 64 - 44 - 350 ),
				'overflow-y': 'scroll',
				'overflow-y': 'auto'
			};
		};
		scope.leftPanelContainer = function () {
			
			return {
				'min-width':0,
				'width': scope.windowWidth/2 - scope.windowWidth/10,
				"max-width":scope.windowWidth - 27,
				'border-left': '1px solid lightgray'
			};
		};
		scope.rightPanel = function () {
			
			return {
				'display':'block',
				'overflow': 'auto',
				'overflow-x': 'hidden',
				'min-width':0,
				'width': -1,
				'padding':0,
				'min-height':100
			};
		};
		scope.filesContainer = function () {
			
			return {
				'overflow-x': 'hidden',
				'overflow-y': 'auto',
				'height': scope.windowHeight - 555,
				'width': '100%',
			};
		};
		scope.$watch(scope.getWindowDimensions, function (newValue, oldValue) {
			
			scope.newWindowDemValue = newValue;
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			scope.mainw = newValue.w/3 - 20;
		}, true);
		
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){
			scope.$apply();
		});
	};
} )
.directive( "workStatus", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			wf:'=?',
			appScope:'=?',
			messageScope:"=",
			cstatuses:"=?"
		},
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/wfStatus.html",
		link: function ( scope, element, attrs, controller ) {
			
			scope.zipCreated = false;
			scope.xlsxCreated = false;
			scope.zipCompiletionError = null;
			scope.xlsxCompiletionError = null;
			if( scope.cstatuses[4] ){
				scope.zipCreated = true;
			}
			if( scope.cstatuses[3] ){
				scope.xlsxCreated = true;
			}
			if( scope.cstatuses[7] ){
				scope.zipCompiletionError = scope.cstatuses[7].StatusTxt;
			}
			if( scope.cstatuses[6] ){
				scope.xlsxCompiletionError = scope.cstatuses[6].StatusTxt;;
			}
			scope.imgPrefix = gv.imgPrefix;
			if( scope.wf && scope.wf.DateInitiated ) {
				scope.wf.DateInitiated = moment( scope.wf.DateInitiated ).format("DD-MM-Y HH:mm:ss");
			};
			scope.showWFFuncMenu = function( event ) {
				$( "#wfFuncsContent" ).css( "display",  "block");
			};
			
			scope.showWFComments = function() {
				return scope.appScope.editTaskComment( true )
			};
			scope.downloadDocList = function() {
				return scope.appScope.model.downloadDocList( scope.appScope.nodeID )
				.then( function( id ) {
					
					window.open(gv.urlPrefix + '?func=ll&objId=' + id + '&objAction=download&viewType=1');
				} )
				.caught( function( err ) {
					$timeout( () => scope.messageScope.alert( "Message", err.message, "error" ), 10 );
				} )
				.finally( function() {
					$timeout( () => scope.$apply(), 10 );
				} );
			};
			scope.downloadDocZIP = function() {
				return scope.appScope.model.downloadDocZIP( scope.appScope.nodeID )
				.then( function( id ) {
					
					window.open(gv.urlPrefix + '?func=ll&objId=' + id + '&objAction=download&viewType=1');
				} )
				.caught( function( err ) {
					$timeout( () => scope.messageScope.alert( "Message", err.message, "error" ), 10 );
				} )
				.finally( function() {
					$timeout( () => scope.$apply(), 10 );
				} );
			}
			
			window.onclick = function(event) {
				if (!event.target.matches('#wfdropdownfuncs')) {
					$( "#wfFuncsContent" ).css( "display",  "none");
				}
			}
		}
	}
} ] )
.directive( "attachments", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			filesList:'=?',
			uploadFilesDialog:'=?',
			appScope:'=?',
			messageScope:'=?',
			readonly:'=?',
			isadmin:'=?',
			node:'=?'
		},
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/atachments.html",
		link: function ( scope, element, attrs, controller ) {
			scope.imgPrefix = gv.imgPrefix;
			scope.urlPrefix = gv.urlPrefix;
			scope.pathData = [{
					id : scope.node,
					name : "Documents"
				}];
			scope.clickLink = function( link ) {
				
				window.open( scope.urlPrefix + link, '_blank' ).focus();
			},
			scope.runWTM = function( dataID ) {
				scope.messageScope.loading( "Please wait." );
				return scope.appScope.model.runWTM( dataID, scope.appScope.nodeID )
				.then( function() {
					scope.messageScope.alert( "", "Document Successfully Generated.", "" );
				} )
				.caught( function( err ) {
					$timeout( () => scope.messageScope.alert( "Message", err.message, "error" ), 10 );
				} )
				.finally( function() {
					$timeout( () => scope.$apply(), 10 );
				} );
			};
			scope.backAttachmentContainerTo = function( parentID, parentName ) {
				let i = 0, ok = false;
				
				for( i = 0; i< scope.pathData.length; i++ ) {
					if( scope.pathData[ i ].id == parentID ) {
						ok = true;
						break;
					}
				}
				if( ok ){
					scope.pathData = _.slice( scope.pathData, 0, i + 1 );
					return scope.appScope.model.getFiles( scope.pathData[i].id )
					.then( function( files ) {
						scope.filesList = files;
						scope.messageScope.close();
					} )
					.caught( function( err ) {
						$timeout( () => scope.messageScope.alert( "Message", err.message, "error" ), 10 );
					} )
					.finally( function() {
						$timeout( () => scope.$apply(), 10 );
					} );
				}
				
			};
			scope.changeAttachmentContainer = function( parentID, parentName ) {
				scope.pathData.push( {
					id : parentID,
					name : parentName
				} );
				scope.messageScope.loading( "Please wait." );
				return scope.appScope.model.getFiles( parentID )
				.then( function( files ) {
					scope.filesList = files;
					scope.messageScope.close();
				} )
				.caught( function( err ) {
					$timeout( () => scope.messageScope.alert( "Message", err.message, "error" ), 10 );
				} )
				.finally( function() {
					$timeout( () => scope.$apply(), 10 );
				} );
			};
			scope.addAtachments = function(){
				return scope.uploadFilesDialog.show("Add files", scope.node )
				.then( function( res ) {
					if( res.ok && res.data.nodeID ) {
						return scope.appScope.model.getFiles( scope.node )
						.then( function( files ) {
							scope.filesList = files;
						} )
					};
				} )
				.caught( function( err ) {
					$timeout( () => scope.messageScope.alert( "Message", err.message, "error" ), 10 );
				} )
				.finally( function() {
					$timeout( () => scope.$apply(), 10 );
				} );
			}
			scope.deleteFile = function( nodeID, key ) {
				scope.messageScope.loading( "Please wait." );
				return scope.appScope.model.deleteFile( nodeID )
				.then( function( res ) {
					_.remove( scope.filesList, { "$$hashKey" : key } );
					scope.messageScope.close();
				} )
				.caught( function( err ) {
					$timeout( () => scope.messageScope.alert( "Message", err.message, "error" ), 10 );
				} )
				.finally( function() {
					$timeout( () => scope.$apply(), 10 );
				} )
			}
		}
	}
} ] )
.directive( "editBigText", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			imgPrefix:"@",
			headerText:"@",
			headerSrc:"@",
			extension:"@",
			nameValidator:"@",
			serverFunc:"@",
			messageScope:"=",
			directiveScope:"="
		},
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/editText.html",
		require: "ngModel",
		link: function ( scope, element, attrs, controller ) {
			
			scope.readonly = false;
			scope.eHeight = 600;
			scope.eWidth = 1200;
			scope.uploadDisabled = true;
			scope.directiveScope = scope;
			
			scope.modalPageContent = function(eHeight, eWidth){
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
			
			scope.modalBlockContent = function(eHeight, eWidth){
				return {
					'height':eHeight-1,
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			
			scope.show = function( hTxt, text, readonly ) {
				scope.readonly = readonly;
				scope.headerText = hTxt;
				scope.text = text;
				$( '#' + scope.id + "__text_block").val(text);
				var dialog	= document.getElementById( scope.id + "_content" );
				$( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );
				$timeout( () => scope.$apply(), 10 );
				return new Promise( function( resolve, reject ) {
					
					dialog.addEventListener( 'click', function handleButtonClicks( e ) {
						if (	e.target.tagName !== 'IMG' && e.target.tagName !== 'img' &&
								e.target.tagName !== 'INPUT' && e.target.tagName !== 'input'&&
								e.target.tagName !== 'BUTTON' && e.target.tagName !== 'button' &&
								e.target.parentElement.tagName !== 'BUTTON' && e.target.parentElement.tagName !== 'button'
							) {
							return;
						};
						if( e.target.id == scope.id + '_CancelButton' ||
							e.target.parentElement.id == scope.id + '_CancelButton' ||
							e.target.id == scope.id + '_close') {
							scope.closeWindow();
							dialog.removeEventListener('click', handleButtonClicks, false);
							let _txt = $( '#' + scope.id + "__text_block").val();
							$( '#' + scope.id + "__text_block").val('');
							return resolve( { "ok" : true, "data" : _txt } );
						};
					} );
				} );
			};
			scope.closeWindow = function() {
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
				
				if( scope.eventInterval ){
					window.clearInterval( scope.eventInterval );
				}
			};
			angular.element( document ).ready( function() {
				$( '#' + scope.id + '_content' ).draggable( { handle:'.popup_block_header_text' } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			} );
		}
	}
} ] )
.directive( "uploadFiles", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			imgPrefix:"@",
			headerText:"@",
			headerSrc:"@",
			extension:"@",
			nameValidator:"@",
			serverFunc:"@",
			messageScope:"=",
			directiveScope:"="
		},
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/uploadFiles.html",
		require: "ngModel",
		link: function ( scope, element, attrs, controller ) {
			
			scope.eHeight = 600;
			scope.eWidth = 1000;
			scope.uploadDisabled = true;
			scope.directiveScope = scope;
			scope.img = gv.imgPrefix;
			
			scope.modalPageContent = function(eHeight, eWidth){
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
			
			scope.modalBlockContent = function(eHeight, eWidth){
				return {
					'height':eHeight-1,
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			
			scope.show = function( hTxt, parentNodeId, callBackFunc ) {
				scope.callBackFunc = callBackFunc;
				scope.finalNodeID = null;
				scope.parentNodeId = parentNodeId;
				scope.headerText = hTxt;
				
				if( scope.filesDropzone ) {
					scope.filesDropzone.options.params = {"func" : scope.serverFunc, "parentID" : scope.parentNodeId };
					scope.filesDropzone.removeAllFiles();
				} else {
					scope.allFiles = 0;
					scope.previewFilesNode = document.querySelector("#files_template");
					
					scope.previewFilesNode.id = "";
					scope.previewFilesTemplate = scope.previewFilesNode.parentNode.innerHTML;
					scope.previewFilesNode.parentNode.removeChild( scope.previewFilesNode );
					scope.filesDropzone = new Dropzone("#uploadFilesForm", { // Make the whole body a dropzone
						url: gv.urlPrefix,
						parallelUploads: 1,
						createImageThumbnails: false,
						previewTemplate: scope.previewFilesTemplate,
						//``acceptedFiles: ".pdf",
						maxFiles: 150,
						autoProcessQueue: false,
						clickable: "#uploadFilesForm",
						previewsContainer: "#files_preview", // Define the container to display the previews
						params: {"func" : scope.serverFunc, "parentID" : scope.parentNodeId, "callBackFunc" : scope.callBackFunc },
						init: function() {
							this.on('success', function( file, res ){
								var ct = file.xhr.getResponseHeader("content-type") || "";
								if (ct.indexOf('html') > -1) {
									scope.modalScope.alert( "Message", "Error dispatching request. You maybe need to log in...", "error");
								}
								if (ct.indexOf( 'json' ) > -1) {
									if( res.ok ) {
										//$( file.previewElement ).css("background","lightgreen");
										$( file.previewElement ).find( ".dz-ok" ).css( 'display', 'block' );
										$( file.previewElement ).find( ".button.cancel" ).css( 'display', 'none' );
										scope.finalNodeID = res.data;
									} else {
										
										$(file.previewElement).addClass("dz-error").find( '.error-message' ).text( res.errMsg );
									}
								}
							} );
							this.on("processing", function() {
								scope.modalScope.loading( "Please, wait.");
								this.options.autoProcessQueue = true;
							});
							
							this.on("queuecomplete", function() {
								this.options.autoProcessQueue = false;
							});
							this.on("complete", function( file ) {
								if( this.getUploadingFiles().length === 0 && this.getQueuedFiles().length === 0 ) {
									scope.modalScope.close();
									scope.disabledUploadAll = true;
									scope.disabledNext = false;
									$timeout( () => scope.$apply(), 10 );
								}
							});
						},
						accept: function(file, done) {
							
							done();
							$timeout( () => scope.$apply(), 10 );
						}
					} );
					$timeout( () => {
						scope.filesDropzone.removeAllFiles();
						scope.$apply();
					}, 10 );
				}
				
				$( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );
				var dialog	= document.getElementById( scope.id + "_content" );
				return new Promise( function( resolve, reject ) {
					scope.eventInterval = window.setInterval( function() {
						if( $("#uploadBtn_" + scope.id ).val() != "" ) {
							scope.uploadDisabled = false;
							window.clearInterval( scope.eventInterval );
							scope.eventInterval = null;
							$timeout( () => scope.$apply(), 10 );
						}
					}, 300 );
					dialog.addEventListener( 'click', function handleButtonClicks( e ) {
						
						if (	e.target.tagName !== 'IMG' && e.target.tagName !== 'img' &&
								e.target.tagName !== 'INPUT' && e.target.tagName !== 'input' &&
								e.target.tagName !== 'BUTTON' && e.target.tagName !== 'button' &&
								e.target.parentElement.tagName !== 'BUTTON' && e.target.parentElement.tagName !== 'button' &&
								e.target.id !== scope.id + "_UploadButton" &&
								e.target.parentElement.id !== scope.id + "_UploadButton"
							) {
							return;
						};
						if ( e.target.id == scope.id + '_UploadButton' || e.target.parentElement.id == scope.id + "_UploadButton") {
							
							return;
						} else {
							scope.closeWindow();
							dialog.removeEventListener('click', handleButtonClicks, false);
							return resolve( { "ok":true, "data":{ "nodeID" : scope.finalNodeID } } );
						};
					});
				});
			};
			scope.closeWindow = function() {
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
				if( scope.eventInterval ){
					window.clearInterval( scope.eventInterval );
				}
			};
			
			scope.uploadAll = function(){
				scope.filesDropzone.processQueue();
			};
			angular.element( document ).ready( function() {
				$( '#' + scope.id + '_content' ).draggable( { handle:'.popup_block_header_text' } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
} ] )
.directive( "uploadFile", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return getfileUploadObj( $compile, $timeout );
} ] )
.directive( "uploadDdmFile", ["$compile", "$timeout", function ( $compile, $timeout ) {
	
	var mdir = angular.copy( getfileUploadObj( $compile, $timeout ) );
	mdir.templateUrl =	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/uploadDdmFile.html";
	var oldLink = mdir.link;
	mdir.link = function( scope, element, attrs, controller ) {
		var retVal = oldLink.apply( oldLink, arguments );
		// your added code here
		scope.matchinhDdmError = '';
		scope.uploadPhase = 0;
		scope.scopetopOffSet = 150;
		scope.fileUploaded = false;
		scope.showOld = scope.show;
		scope.allCascadeDictionariesAttributes = [];
		scope.allAttrs = [];
		scope.checkDisabled = function() {
			if( scope.fileUploaded ) {
				return "disabled";
			} else {
				return ""
			}
		};
		scope.show = function( hTxt, parentNodeId, fileName, xs ){
			// Preparation for Cross Attrs Logic <<
			scope.allAttrs = [];
			scope.fileUploaded = false;
			scope = $.extend( scope, xs );
			scope.contractors[ "ID" ] = "contractor";
			scope.contractors[ "categoryKey" ] = [ 1, 1 ];
			scope.contractors[ "primaryDicts" ] = [];
			scope.contractors[ "secondaryDicts" ] = [ {
				"SecondaryDictID" : xs.contractsDictionaryID,//50004,
				"PrimaryDictID" : xs.contractorsDictionaryID,//50011,
				"Order" : 1,
				"ID" : "contract",
				"AndOr" : "And" }
			];
			scope.contractors["values"] = [];
			
			scope.contracts[ "ID" ] = "contract";
			scope.contracts[ "categoryKey" ] = [ 1, 2 ];
			scope.contracts[ "values" ] = [];
			scope.contracts[ "primaryDicts" ] = [ {
				"PrimaryDictID" : xs.contractorsDictionaryID,//50011,
				"SecondaryDictID" : xs.contractsDictionaryID,//50004,
				"Order" : 1,
				"ID" : "contractor",
				"AndOr" : "And" }
			];
			scope.contracts[ "secondaryDicts" ] = [];
			
			scope.projects[ "ID" ] = "project";
			scope.projects[ "categoryKey" ] = [ 1, 3 ];
			scope.projects[ "values" ] = [];
			
			scope.allAttrs = {
				"{1,1}" : { "Children":[ scope.contractors] },
				"{1,2}" : { "Children":[ scope.contracts ] }
			};
			
			for( k of Object.keys( scope.allAttrs ) ) {
				for( c of scope.allAttrs[ k ].Children ) {
					scope.allCascadeDictionariesAttributes.push( c );
				}
			}
			// Preparation for Cross Attrs Logic >>
			
			scope.projectDependecy = null;
			for( i = 0; i<scope.compliances.length; i++ ){
				scope.compliances[i]["xlsxColumn"] = null;
			}
			
			scope.matchinhDdmError = '';
			$timeout( () => {
				
				$("#_Attr_1_contractor_1").val('');
				$("#_Attr_1_contract_2").val('');
				$("#_Attr_1_project_3").val('');
				scope.$apply();
			}, 10 );
			return scope.showOld( hTxt, parentNodeId, fileName);
		};
		scope.closeWindow = function() {
			angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
			if( scope.fileElement.files.length > 0 ){
				
				scope.fileElement.value = "";
				scope.viewElement.value = "";
			}
			scope.uploadPhase = 0;
			scope.isShow = false;
			scope.uploadDisabled = true;
			scope.xlsxColumns = [];
		};
		scope.getHeaderRowFromXLSX = function() {
			
			scope.modalScope.loading( "Please wait." );
			var formData = new FormData();
			formData.append( "func", "ddcatalog.getHeaderRowFromXLSX" );
			formData.append( "file", scope.fileElement.files[ 0 ] );
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				processData: false,
				contentType: false,
				data: formData
			} ) )
			.then( function( res ){
				if( res.ok ) {
					
					return Promise.resolve( res.data );
				} else {
					
					throw new Error( res.errMsg )
				}
			} )
		};
		
		scope.getDDMByID = function( ddmID ) {
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func":"ddcatalog.getDDMByID",
					"ddmID":ddmID,
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					
					return Promise.resolve( res.data );
				} else {
					
					throw new Error( res.errMsg )
				}
			} )
		};
		
		scope.upload = function() {
			scope.reurnData = {"ok":false};
			if( scope.uploadPhase == 0 ) {
				scope.uploadPhase = 1;
				//getDDMDocumentsData
				if( !scope.projects[ "values" ][ 0 ] ) {
					scope.uploadPhase = 0;
					scope.modalScope.alert( "", "Project Field Is Required.", "warning" );
					return;
				}
				if( !scope.contractors[ "values" ][ 0 ] ) {
					scope.uploadPhase = 0;
					scope.modalScope.alert( "", "Contractor Field Is Required.", "warning" );
					return;
				}
				if( !scope.contracts[ "values" ][ 0 ] ) {
					scope.uploadPhase = 0;
					scope.modalScope.alert( "", "Contract Field Is Required.", "warning" );
					return;
				}
				return scope.getDDMByID( scope.projects[ "values" ][ 0 ] )
				.then( function( ddmData ) {
					
					if( ddmData.length > 0 ) {
						throw new Error( "DDM already exist." );
					}else {
						scope.matchinhDdmError = "";
						$timeout( () => scope.$apply(), 10 );
					}
					return scope.getHeaderRowFromXLSX()
					.then( function( res ) {
						
						scope.fileUploaded = true;
						scope.xlsxColumns = res;
						scope.modalScope.close();
						scope.uploadPhase = 2;
					} )
				} )
				.caught( function( err ) {
					
					scope.uploadPhase = 0;
					scope.matchinhDdmError = err.message;
					scope.modalScope.close();
				} )
				.finally( function() {
					$timeout( () => scope.$apply(), 10 );
				} );
			} else if( scope.uploadPhase == 2 ) {
				
				for( x in scope.compliances ) {
					
					if( x.isRequired && !x.xlsxColumn ) {
						
						scope.matchinhDdmError = "The [" + x. Name + "] field is empty.";
						$timeout( () => scope.$apply(), 10 );
						return false;
					}
				};
				
				scope.modalScope.loading( "Please wait." );
				var formData = new FormData();
				
				let data = {
					contractor : scope.contractors[ "values" ][ 0 ],
					contractorName : $("#_Attr_1_contractor_1").val(),
					contract : scope.contracts[ "values" ][ 0 ],
					contractName : $("#_Attr_1_contract_2").val(),
					project : scope.projects[ "values" ][ 0 ],
					projectName : $("#_Attr_1_project_3").val(),
					projectDependecy: scope.projectDependecy,
					compliances: scope.compliances
				}
				formData.append( "func", scope.serverFunc );
				formData.append( "file", scope.fileElement.files[0] );
				formData.append( "data", JSON.stringify( data ) );
				formData.append( "uploadedFileName", scope.fileName );
				formData.append( "callbackFunc", scope.callbackFunc );
				return Promise.resolve( $.ajax({
					type: "POST",
					url: gv.urlPrefix,
					processData: false,
					contentType: false,
					data: formData
				}) )
				.then( function( res ){
					if( res.ok ) {
						return scope.modalScope.alert( "", "Data Successfully saved.", "ok" )
						.then( function() {
							$("#_Attr_1_contractor_1").val('');
							$("#_Attr_1_contract_2").val('');
							$("#_Attr_1_project_3").val('');
							scope.reurnData = { "ok" : true };
							scope.closeWindow();
						} )
					} else {
						scope.matchinhDdmError = res.errMsg;
						scope.modalScope.close();
					}
					return;
				} )
				.finally( function(){
					$timeout( () => scope.$apply(), 10 );
				} )
			}
		};
		return retVal;
	}
	
	return mdir;
} ] )
.directive( "editTaskComment", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			imgPrefix:"@",
			headerText:"@",
			headerSrc:"@",
			extension:"@",
			nameValidator:"@",
			serverFunc:"@",
			messageScope:"=",
			directiveScope:"="
		},
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/editTaskComment.html",
		link: function ( scope, element, attrs, controller ) {
			
			scope.eHeight = 600;
			scope.eWidth = 1200;
			scope.uploadDisabled = true;
			scope.directiveScope = scope;
			scope.moment = moment;
			
			scope.modalUploadPageContent  = function(eHeight, eWidth){
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
			scope.modalBlockContent = function( eHeight, eWidth ) {
				return {
					'height':eHeight-1,
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			
			scope.modalPageContent = function(eHeight, eWidth){
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
			
			scope.changeText = function( e ) {
				scope.text = e.text;
			};
			scope.show = function( hTxt, text, history, readonly ) {
				scope.readonly = ( readonly ) ? true : false;
				scope.headerText = hTxt;
				scope.text = text;
				scope.isShow = true;
				scope.history = history;
				var dialog	= document.getElementById( scope.id + "_content" );
				$( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );	
				return new Promise( function( resolve, reject ) {
					
					scope.eventInterval = window.setInterval( function() {
						if( !scope.isShow ) {
							angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
							window.clearInterval( scope.eventInterval );
							scope.eventInterval = null;
							$timeout( () => scope.$apply(), 10 );
							return resolve( { "ok":scope.action, "data": scope.text } );
						}
					}, 300 );
				} );
			};
			scope.closeWindow = function() {
				scope.action = false;
				scope.isShow = false;
			};
			scope.save = function() {
				scope.action = true;
				scope.isShow = false;
			};
			angular.element( document ).ready( function() {
				$( '#' + scope.id + '_content' ).draggable( { handle:'.popup_block_header_text' } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
} ] )
.directive( "editableCell", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			datavalue: "=",
			datachangeexternalfunc: "&"
		},
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/editableCell.html",
		//require: "ngModel",
		link: function ( $scope, element, attrs, controller ) {
			$scope.valueChanged = false;
			$scope.value=$scope.datavalue;
			angular.element( document ).ready(function() {
				let _id = "EditCellElement";
				$scope.valueElement = document.getElementById( _id );
				$scope.valueElement.focus();
				$scope.valueElement.onfocus = $scope.onFocus;
				$scope.valueElement.onblur = $scope.onBlur;
			} );
			$scope.changeValue = function() {
				$scope.datachangeexternalfunc();
				$scope.valueChanged = true;
			}
			$scope.onBlur = function() {
				
				$scope.$parent.currentRow[ $scope.$parent.currentCol.id ].value = $scope.value;
				$scope.$parent.currentRow[ $scope.$parent.currentCol.id ].edited = $scope.valueChanged;
				$scope.$parent.dataChanged = $scope.valueChanged;
				$( "#cell_" + $scope.$parent.currentRow.$$hashKey + "_" + $scope.$parent.currentCol.$index ).html( "&nbsp;&nbsp;" + $scope.value );
				$timeout( () => {
					$scope.$parent.$apply();
					element.remove();
					$scope.$destroy();
				}, 10 );
			}
		}
	} } 
] )
.directive( "editableGrid", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {  
			columns: '=',
			rows: '=',
			typeid: '@',
			imgPrefix: '@',
			doselect: '&',
			rowDoubleClick: '&',
			datachangeexternalfunc: '&',
			datachanged: '=',
			directiveScope: '=',
			messages:'='
		},
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/editableGrid.html",
		link: function ( $scope, element, attrs, controller ) {
			
			$scope.id = $scope.$id;
			$scope.showedColumns = 1;
			$scope.dataChanged = false;
			$scope.ResizibleColumnListener = null;
			
			if( $scope.columns ) {
				
				for ( c of $scope.columns ) {
					
					if( c.show ) {
						
						$scope.showedColumns++;
					}
				}
			};
			
			$scope.$watch('columns', function() {
				if( $scope.columns ) {
					
					for ( c of $scope.columns ) {
						
						if( c.show ) {
							
							$scope.showedColumns++;
						}
					}
				}
			} );
			
			$scope.directiveScope = $scope;
			
			$scope.eventInterval = window.setInterval( function() {
				if( $('.ResizibleColumn_' + $scope.$id ).length > 0 ) {
					window.clearInterval( $scope.eventInterval );
					$scope.eventInterval = null;
					$timeout( () => {
						
						$scope.ResizibleColumnListener = $('.ResizibleColumn_' + $scope.$id );
						for ( element of $scope.ResizibleColumnListener ) {
							
							$( element ).sizeChanged( function( oldSize, newSize, el ) {
								
								let classes = $(el).attr( "class" );
								let resizebleClass = classes.split(' ')[ 1 ];
								let cell, resizebleCells = $('.' + resizebleClass );
								for ( cell of resizebleCells ) {
									
									$(cell).width( newSize.width );
								}
							} );
						}
					} );
				}
			} );
		},
		controller: ["$scope", function( $scope ) {
			var ctrlBody = {
				selectedRowKey : null,
				prewSelectedRowKey : null,
				order : 'desc',
				checkOddRow : function( index, selected ) {
					if( !selected ){
						if( index%2 ){
							return true
						} else {
							return false
						}
					} else {
						return false;
					}
				},
				
				editCell : function( row, col, index ) {
					if( $scope.rowDoubleClick ){
						return;
					}
					if( !col.editable ) {
						return;
					}
					$scope.currentRow = row;
					$scope.currentCol = col;
					$scope.currentCol[ "$index" ] = index;
					$timeout( () => {
						
						var el = $compile( "<editable-cell datachangeexternalfunc='changeCellValue()' datavalue='currentRow[ currentCol.id ].value'></editable-cell>" )( $scope );
						let __id = "#cell_" + ( ( row.$$hashKey )? row.$$hashKey : '' ) + "_" + index;
						$( __id ).html('');
						$( __id ).append( el );
					}, 10 );
				},
				
				changeCellValue : function() {
					$scope.changedScope = $scope;
					$scope.dataChanged = true;
					$scope.datachangeexternalfunc();
				},
				
				changeFilteredValue : function() {
					
					$scope.rows = $scope.defaultRows;
					var row, key, searchRes = [];
					for( row of $scope.rows ) {
						for( key of Object.keys(row) ) {
							if( row[ key ] && row[ key ].value ) {
								var ch = _.include( ( row[ key ].value ).toString().toUpperCase(), $scope.filteredValue.toUpperCase() );
								if( ch ) {
									searchRes.push( row );
									break;
								}
							}
						}
					};
					$scope.rows = searchRes;
					$timeout( () => $scope.$apply(), 10 );
				},
				
				rowClickAction : function( row ) {
					
					$scope.selectedRowKey = row.$$hashKey;
					var objR = _.find( $scope.rows, {'$$hashKey':$scope.selectedRowKey} )
					$scope.selectedRow = objR;
					$scope.doselect( { data : $scope.selectedRow } );
					$scope.prewSelectedRowKey = $scope.selectedRowKey
				},
				
				rowDoubleClickFunc : function( row ) {
					
					$scope.dbClickWatch = $scope.$watch( 'selectedRow', function() {
						$scope.selectedRow = row;
						if( $scope.rowDoubleClick ) {
							
							$scope.rowDoubleClick();
							$scope.dbClickWatch();
						}
					} );
				},
				
				rowClick : function( row ) {
					if( $scope.$parent.calbackGridClick ){
						$scope.$parent.calbackGridClick( row );
					}
					
					$timeout( () => {
						$scope.defaultRows = $scope.rows;
						
						if( $scope.selectedRowKey != row.$$hashKey && ( !$scope.changedScope || $scope.changedScope.$id != $scope.$id ) ) {
							if( $scope.dataChanged ) {
								
								$scope.modalScope.confirm( "", "Data changed. Continue?", "warning")
								.then( function ( res ) {
									if( res ){
										$scope.dataChanged = false;
										$timeout( () => $scope.rowClickAction( row ), 10 );
									} else {
										$scope.dataChanged = true;
									}
								} )
							} else {
								$timeout( () => $scope.rowClickAction( row ), 10 );
							}
						} else {
							$timeout( () => $scope.rowClickAction( row ), 10 );
						}
					}, 300 );//200 for dbClick
				},
				rowUnSelect : function() {
					$scope.selectedRowKey = null;
					$scope.selectedRow = null;
					$timeout( () => $scope.$apply(), 10 );
				},
				sort : function( col ){
					if( $scope.order == 'desc' ){
						$scope.order = 'asc';
					} else {
						$scope.order = 'desc'
					}
					$scope.rows =_.sortByOrder( $scope.rows, [ col["id"] ],[$scope.order]);
					$timeout( () => $scope.$apply(), 10 );
				}
				
			};
			
			$timeout(function() {
				$scope = $.extend( $scope, ctrlBody);
			} );
			
		} ]
	}
} ] );