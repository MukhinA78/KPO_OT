angular.module( "Directives", ["ng"] )
.directive( "addTemplateDialog", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			headerText:"@", 
			imgPrefix:"@",
			contentTemplate:"@",
			footerTemplate:"@",
			eHeight:"@",
			eWidth:"@",
			createclick:"&",
			newTemplateName:"@",
			newTemplateDescription:"@",
			error: "=",
			actionImage: "="
		},
		template:	"<div class='addNewTemplate_block'> " +
					"	<div 	class='addNewTemplate_block_content' " +
					"			id='{{id}}_content' " +
					"			style='height:{{eHeight}}px;width:{{eWidth}}px;margin-top : {{marginTop}}px; margin-left: {{marginLeft}}px;'>" +
					"		<div class='addNewTemplate_block_header' id='{{id}}_header'>" +
					"			<table style='height:100%;'>" +
					"				<tr>" +
					"					<td style='width:100%' align='Left' class='popup_block_header_text'>" +
					"						&nbsp;&nbsp;<b>{{headerText}}</b>" +
					"					</td>" +
					"					<td>" +
					"						<img alt=''  width='16' height='16' src='{{imgPrefix}}pawdattributes/img/icon-close.png' style='margin-right:5px;' ng-click='closeTopWindow()'/>" +
					"					</td>" +
					"				</tr>" +
					"			</table>" +
					"		</div>" +
					"		<div class='addNewTemplate_block_page' id='{{id}}__block_page' style='height:{{eHeight-60}}px;width:{{eWidth}}px;'>" +
					"			<br/>" +
					"			<table style='width:100%;'>" +
					"				<tr>" +
					"					<td style='width:150px;' align='left'> " +
					"						" + gv.translates.templateNameXLATEMsg + ":" +
					"					</td>" +
					"					<td align='right' style='padding-right:8px;'>" +
					"						<input type='text'  ng-model='newTemplateName' style='width:100%;'>" +
					"					</td>" +
					"				</tr>" +
					"				<tr>" +
					"					<td style='width:150px;' align='left'>" +
					"						" + gv.translates.templateDescriptionXLATEMsg + ":" +
					"					</td>" +
					"					<td align='right' style='padding-right:10px;'>" +
					"						<textarea type='text' ng-model='newTemplateDescription'  style='width:100%;'></textarea>" +
					"					</td>" +
					"				</tr>" +
					"			</table>" +
					"		</div>" +
					"		<div class='addNewTemplate_block_footer' style='width:{{eWidth}}px;'>" +
					"			<table style='width:100%;height:100%'>" +
					"				<tr>" +
					"					<td style='color:red;'>&nbsp;<b>{{error}}</b></td> " +
					"					<td align='right' style='padding-right:5px;'> " +
					"						<img 	width='20' " +
					"								height='20' " +
					"								id='createtemplateButton' " +
					"								src='data:image/png;base64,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'/>" +
					"					</td>" +
					"				</tr>" +
					"			</table>" +
					"		</div>" +
					"	</div>" +
					"</div>",
		link: function ( scope, element, attrs, controller ) {
			
			angular.element('#createtemplateButton').bind('click', function() {
				Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func"	:	"pawdpermtemplatesadmin.getNewTemplateID",
					}
				} ) )
				.then( function( res ){
					if( res.ok && res.data ){
						scope.createclick( { data : { description: scope.newTemplateDescription, name:scope.newTemplateName, id:res.data[1][0]['ID'] } } );
						scope.newTemplateName = "";
						scope.newTemplateDescription = ""; 
					} else {
						throw new Error( res.errMsg )
					}
				} )
				.caught( function( err ) {
					console.log("Erorr. ", err.message );
				} )
				
			}); 
			scope.closeTopWindow = function() {
				scope.error = null;
				scope.newTemplateName = "";
				scope.newTemplateDescription = ""; 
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
} ] )
/*
РњРѕРґР°Р»СЊРЅРѕРµ РѕРєРЅРѕ СЂРµРґР°РєС‚РёСЂРѕРІР°РЅРёСЏ С€Р°Р±Р»РѕРЅР°
*/
.directive( "editTemplateDialog", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {			
			id:"@",
			headerText:"@", 
			imgPrefix:"@",
			contentTemplate:"@",
			footerTemplate:"@",
			eHeight:"@",
			eWidth:"@",
			createclick:"&",
			newTemplateName:"@",
			newTemplateDescription:"@",
			error: "=",
			actionImage: "=",
			data: "="
		},
		template:	"<div class='addNewTemplate_block'> " +
					"	<div 	class='addNewTemplate_block_content' " +
					"			id='{{id}}_content' " +
					"			style='height:{{eHeight}}px;width:{{eWidth}}px;margin-top : {{marginTop}}px; margin-left: {{marginLeft}}px;'>" +
					"		<div class='addNewTemplate_block_header' id='{{id}}_header'>" +
					"			<table style='height:100%;'>" +
					"				<tr>" +
					"					<td style='width:100%' align='Left' class='popup_block_header_text'>" +
					"						&nbsp;&nbsp;<b>{{headerText}}</b>" +
					"					</td>" +
					"					<td>" +
					"						<img alt=''  width='16' height='16' src='{{imgPrefix}}pawdattributes/img/icon-close.png' style='margin-right:5px;' ng-click='closeTopWindow()'/>" +
					"					</td>" +
					"				</tr>" +
					"			</table>" +
					"		</div>" +
					"		<div class='addNewTemplate_block_page' id='{{id}}__block_page' style='height:{{eHeight-60}}px;width:{{eWidth}}px;'>" +
					"			<br/>" +
					"			<table style='width:100%;'>" +
					"				<tr>" +
					"					<td style='width:150px;' align='left'> " +
					"						" + gv.translates.templateNameXLATEMsg + ":" +
					"					</td>" +
					"					<td align='right' style='padding-right:8px;'>" +
					"						<input type='text'  ng-model='newTemplateName' style='width:100%;'>" +
					"					</td>" +
					"				</tr>" +
					"				<tr>" +
					"					<td style='width:150px;' align='left'>" +
					"						" + gv.translates.templateDescriptionXLATEMsg + ":" +
					"					</td>" +
					"					<td align='right' style='padding-right:10px;'>" +
					"						<textarea type='text' ng-model='newTemplateDescription'  style='width:100%;'></textarea>" +
					"					</td>" +
					"				</tr>" +
					"			</table>" +
					"		</div>" +
					"		<div class='addNewTemplate_block_footer' style='width:{{eWidth}}px;'>" +
					"			<table style='width:100%;height:100%'>" +
					"				<tr>" +
					"					<td style='color:red;'>&nbsp;<b>{{error}}</b></td> " +
					"					<td align='right' style='padding-right:5px;'> " +
					"						<img 	width='20' " +
					"								height='20' " +
					"								id='edittemplateButton' " +
					"								src='data:image/png;base64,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'/>" +
					"					</td>" +
					"				</tr>" +
					"			</table>" +
					"		</div>" +
					"	</div>" +
					"</div>",
		link: function ( scope, element, attrs, controller ) {
			angular.element('#edittemplateButton').bind('click', function() {
				scope.createclick( scope.data );
			}); 
			scope.closeTopWindow = function() {
				scope.error = null;
				scope.newTemplateName = "";
				scope.newTemplateDescription = ""; 
				angular.element( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeOut( 1 );
				
			}
			angular.element( document ).ready( function() {
				$( "#" + scope.id + "_content" ).draggable( { handle:".popup_block_header_text" } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
				console.log(5555);
			});
		}
	}
 } ] )