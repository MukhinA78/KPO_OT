angular.module( "DDMInfo", ["ng"] )

.directive( "ddmInfo", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			imgPrefix:"@",
			headerText:"@",
			headerSrc:"@",
			messageScope:"=",
			directiveScope:"=",
			appScope:'=?'
		},
		editableFields:	[],
		templateUrl:	"../img/kpodocextension/DigitalCatalog/XLSXUploader/directiveTemplates/DDMInfoDirective.html",
		link: function ( scope, element, attrs, controller ) {
			
			scope.eHeight = 345;
			scope.eWidth = 500;
			scope.dataChanged = false;
			scope.directiveScope = scope;
			scope.modalPageContent = function(eHeight, eWidth){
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
			
			scope.show = function( hTxt, ddmInfo ) {
				
				scope.headerText = hTxt;
				scope.ok = true;
				scope.closed = false;
				ddmInfo.CreateDate.value = moment( ddmInfo.ModifyDate.value ).format( 'DD/MM/YYYY hh:mm' );
				ddmInfo.ModifyDate.value = moment( ddmInfo.ModifyDate.value ).format( 'DD/MM/YYYY hh:mm' );
				scope.ddmInfo = $.extend( true, {}, ddmInfo );
				$( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );
				$timeout( () => scope.$apply(), 10 );
				return new Promise( function( resolve, reject ) {
					
					scope.$watch('closed', function() {
						if( scope.closed == true ){
						
							return resolve( { "ok" : scope.ok, "data" : { "changed" : scope.dataChanged } } );
						};
					} );
				} );
			};
			scope.closeWindow = function() {
				scope.closed = true;
				$timeout( () => {
					
					angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
					if( scope.eventInterval ){
						window.clearInterval( scope.eventInterval );
					}
				}, 10 );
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