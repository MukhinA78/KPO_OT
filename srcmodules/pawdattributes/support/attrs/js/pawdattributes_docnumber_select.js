var DocNumber = ( function () {
	
	return {
		DocNumber : function ( fieldPrefix, settings, messages, url ) {
			var self = this;
			
			var content = {
				_fieldPrefix : fieldPrefix,
				_settingsData : settings,
				_messages : messages,
				setRegValueToDB : function( value ) {
					return Promise.resolve( $.ajax({
						type: "POST",
						url: self._settingsData.urlPrefix,
						data: {
							"func"	:	"pawdattributes.setRegValueToDB",
							"objID"	:	self._settingsData.objID,
							"parentID" :	self._settingsData.parentID,
							"cacheID" :	self._settingsData.cacheID,
							"value"	:	value
						}
					}) )
					.then( function( res ){
						return res
					} )
				},
				checkRepeatEditValue : function( value ) {
					return Promise.resolve( $.ajax({
						type: "POST",
						url: self._settingsData.urlPrefix,
						data: {
							"func"	:	"pawdattributes.checkRepeatRegEditValue",
							"objID" :	( self._settingsData.objID )?self._settingsData.objID:self._settingsData.cacheID * 1000,
							"parentID" :	self._settingsData.parentID,
							"value"	:	value
						}
					}) )
					.then( function( res ){
						if( res.ok ){
							if( res.value ){
								return true
							} else {
								throw new Error( res.errMsg );
							}
						} else {
							throw new Error( res.errMsg );
						}
					} )
				},
				openEditWindow : function() {
					$( "#" + self._fieldPrefix + "_editWindow" ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn(1);
					var value = $( "#" + self._fieldPrefix ).val();
					if( self._settingsData.templateExistNumber ) {
						$( "#" + self._fieldPrefix + "_EditField" ).attr( "hidden", false )
						$( "#" + self._fieldPrefix + "_EditField" ).val( value.substr(value.length - 4 ) );
					} else {
						$( "#" + self._fieldPrefix + "_EditField" ).val('');
						$( "#" + self._fieldPrefix + "_EditField" ).attr( "hidden", true );
					}
				},
				closeEditWindow : function() {
					$( "#" + self._fieldPrefix + "_editWindow" ).css( {'filter' : 'alpha(opacity=80)'} ).fadeOut(1);
					$( "#" + self._fieldPrefix + "_popup_block_page_loading" ).css( {'display' : 'none'} );
				},
				closeMsgEditWindow : function() {
					$( "#" + self._fieldPrefix + "_msgWindow" ).css( {'filter' : 'alpha(opacity=80)'} ).fadeOut(1);
				},
				setEditValue : function() {
					var prefixVal = $( "#" + self._fieldPrefix + "_PrefixEditField" ).val(),
						numberVal = $( "#" + self._fieldPrefix + "_EditField" ).val();
					if( numberVal.length < 4 ){
						var i, _v = numberVal;
						for ( i = 0; i < ( 4 - numberVal.length ); i++ ) {
							_v = '0' + _v;
						}
						numberVal = _v;
					}
					var value = prefixVal + numberVal;
					$( "#" + self._fieldPrefix + "_fade_load" ).css( {'filter' : 'alpha(opacity=80)'} ).fadeIn(1);
					
					return self.checkRepeatEditValue( value )
					.then( function( res ){
						
						if( res ){
							
							return self.setRegValueToDB( value )
							.then( function( res ){
								
								if( res.ok ) {
									$( "#" + self._fieldPrefix ).val( res.value );
									$( "#" + self._fieldPrefix + "_valueContent" ).html( res.value );
									if( res.doRename && self._settingsData.objID ) {
										$( "#" + self._settingsData.newDocNameId ).html( res.value );
									}
									self.closeEditWindow();
									return true;
								} else {
									throw new Error( res.errMsg );
								}
							} )
						} 
					} )
					.caught( function( err ){
						setTimeout( function(){
							$( "#" + self._fieldPrefix + "_popup_msg_block_page" ).html( err.message );
							$( "#" + self._fieldPrefix + "_msgWindow" ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn(1);
						} );
					} )
					.finally( function() {
						$( "#" + self._fieldPrefix + "_fade_load" ).css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
					})
				},
				getPrefix : function( prefixTemplate, parentID, objID ) {
					if( self._settingsData.prefixOfNumberIsTemplate ) {
						return Promise.resolve( $.ajax( {
							type: "POST",
							url: self._settingsData.urlPrefix,
							data: {
								"func"		:	"pawdattributes.getDocNumberPrefix",
								"parentID"	:	parentID,
								"objID"	:	objID,
								"template"	:	prefixTemplate,
								"rules"		:	JSON.stringify( self._settingsData.Rules )
							}
						}) )
						.then( function( res ) {
							if( res.ok ){
								return res.prefix
							} else {
								throw new Error( res.errMsg )
							}
						} )
					} else {
						return Promise.resolve( self._settingsData.prefixOfNumber )
					}
				},
				init : function() {
					self.getPrefix( self._settingsData.prefixOfNumber, self._settingsData.parentID, self._settingsData.objID)
					.then( function( prefix ) {
						
						if( self._settingsData["objAction"] == "wizard" && self._settingsData["displayValue"] ) {
							self.setEditValue();
						}
						$( "#" + self._fieldPrefix + "_PrefixEditField" ).val( prefix )
						$( "#" + self._fieldPrefix + "_EditField" ).mask( '0000' );
						
						$( "#" + self._fieldPrefix + "_SaveAction" ).on( "click", function() {
							self.setEditValue();
						} );
						
						$( "#" + self._fieldPrefix + "_EditField" ).on( "keypress", function( e, v ) {
							var keyCode = e.keyCode || e.which;
							if (keyCode == '13'){
								setEditValue();
								return false
							}
						} );
						
						$( "#" + self._fieldPrefix + "_editDocNumber" ).on( "click", function(){
							self.openEditWindow();
						} );
						
						$( "#" + self._fieldPrefix + "_closeTopWindow" ).on("click", function(){
							self.closeEditWindow();
						});
						$( "#" + self._fieldPrefix + "_closeMsgTopWindow" ).on("click", function(){
							self.closeMsgEditWindow();
						});
						$( "#" + self._fieldPrefix + "_Clear" ).on( "click", function(){
							$( "#" + self._fieldPrefix ).val( "" );
							$( "#" + self._fieldPrefix + "_EditField" ).val( "" );
							$( "#" + self._fieldPrefix + "_valueContent" ).html( "" );
							//$( "#" + _settingsData.newDocNameId ).html( "" );
						} );
						$( "#" + self._fieldPrefix + "_genDocNumber" ).on("click", function(){
							$( "#" + self._fieldPrefix + "_fade_load" ).css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
							return Promise.resolve( $.ajax({
								type: "POST",
								url: self._settingsData.urlPrefix,
								data: {
									"func"		:	"pawdattributes.setDocNumber",
									"rules"		:	JSON.stringify(self._settingsData.Rules ),
									"objID"		:	self._settingsData.objID,
									"template"	:	self._settingsData.template
								}
							}) )
							.then( function( res ) {
								if( res.ok ) {
									$( "#" + self._fieldPrefix ).val( res.data );
									$( "#" + self._fieldPrefix + "_valueContent" ).html( res.data );
									if( res.doRename ) {
										$( "#" + self._settingsData.newDocNameId ).html( res.data );
									}
								} else {
									throw new Error( res.errMsg )
								}
							})
							.caught( function( err ){
								setTimeout( function(){
									$( "#" + self._fieldPrefix + "_popup_msg_block_page" ).html( err.message );
									$( "#" + self._fieldPrefix + "_msgWindow" ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn(1);
								} );
							})
							.finally( function() {
								$( "#" + self._fieldPrefix + "_fade_load" ).css( {'filter' : 'alpha(opacity=80)'} ).fadeOut( 1 );
							})
						});
						$( "#" + self._fieldPrefix + "_popup_block_content").draggable( { handle : '.popup_block_header_text' } );
						$( "#" + self._fieldPrefix + "_popup_block_msg_content").draggable( { handle : '.popup_block_header_text' } );
					} )
				}
			}
			$.extend(true, this, content);
			var that = this;
			setTimeout( function(){
				that.init();
			} )
		}
		
	}.DocNumber
} )();