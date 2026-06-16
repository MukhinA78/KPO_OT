angular.module( "Directives", ["ng"] )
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
		templateUrl:	"../img/sscommon/ExportUesersToGroups/templates/uploadFile.html",
		require: "ngModel",
		link: function ( scope, element, attrs, controller ) {
			scope.res = { "ok":true,"data":null };
			scope.eHeight = 115;
			scope.eWidth = 600;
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
				
				if (file && file.name.match( scope.nameValidator )){
					
					return true;
				} else {
					scope.modalScope.alert("", "No valid xml file.", "message");
					scope.fileElement.value = "";
					scope.viewElement.value = "";
					return false;
				}
			};
			scope.modalBlockContent = function(eHeight, eWidth){
				return {
					'height':eHeight-1,
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			
			scope.show = function( hTxt ) {
				scope.isShow = true;
				scope.headerText = hTxt;
				$( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );
				scope.dialog	= document.getElementById( scope.id + "_content" );
				return new Promise( function( resolve, reject ) {
					scope.eventInterval = window.setInterval( function() {
						if( !scope.isShow ) {
							scope.closeWindow();
							return resolve( scope.res );
						}
					}, 300 );
				});
			};
			
			scope.closeWindow = function() {
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
				if( scope.fileElement.files.length > 0 ){
					scope.fileElement.value = "";
					scope.viewElement.value = "";
				}
				if( scope.eventInterval ){
					window.clearInterval( scope.eventInterval );
				}
				scope.isShow = false;
			};
			
			scope.upload = function(){
				
				return scope.modalScope.confirm( "", "Are you sure?", "confirm" )
				.then( function( ok ) {
					if( ok ) {
						scope.modalScope.loading( "Please, wait." );
						var formData = new FormData();
						formData.append("func", scope.serverFunc );
						formData.append( "file", scope.fileElement.files[0] );
						return Promise.resolve( $.ajax({
							type: "POST",
							url: gvars.urlPrefix,
							processData: false,
							contentType: false,
							data: formData
						}) )
						.then( function( res ){
							scope.modalScope.close();
							scope.res = res;
							if( res.ok ) {
								scope.isShow = false;
								scope.res = { "ok":true, "data": res.data };
							}
							
							return Promise.resolve( res );
						} )
					} else {
						return Promise.resolve( scope.res );
					}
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
} ] )
.directive('maincontent', function ($window) {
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
} );
