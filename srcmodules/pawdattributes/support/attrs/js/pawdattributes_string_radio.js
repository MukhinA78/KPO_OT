var StringRadio = (function () {
	 // constructor
	StringRadio = function ( fieldPrefix, values, valueIndicatingExtension, value ) {
		this.fieldPrefix = fieldPrefix;
		this.values = values;
		this.value = value;
		this.valueIndicatingExtension = valueIndicatingExtension;
		this.extensionValue = "";
		this.init = function(){
			var i = 0, isExt = true;
			for( i = 1; i <= this.values.length; i++ ){
				if( this.values[ i ] == this.value && this.value != this.valueIndicatingExtension ) {
					$( "#" + this.fieldPrefix + "_extension" ).css( 'display', 'none' );
					isExt = false;
				}
			}
			if( isExt ) {
				this.extensionValue = this.value;
				for( i = 1; i <= this.values.length; i++ ){
					if( $( "#" + this.fieldPrefix + "_" + i ).val() == this.valueIndicatingExtension ) {
						$( "#" + this.fieldPrefix + "_" + i ).prop( 'checked', true );
						$( "#" + this.fieldPrefix + "_extension" ).css( 'display', 'inherit' );
						$( "#" + this.fieldPrefix + "_LabelExtension" ).css( 'display', 'inherit' );
					}
				}
			}
		};
		this.selectValue = function( value ) {
			this.value = value;
			if( this.value != this.valueIndicatingExtension ){
				$( "#" + this.fieldPrefix ).val( value );
				$( "#" + this.fieldPrefix + "_extension" ).css( 'display', 'none' );
				$( "#" + this.fieldPrefix + "_LabelExtension" ).css( 'display', 'none' );
			} else {
				$( "#" + this.fieldPrefix ).val( this.extensionValue );
				$( "#" + this.fieldPrefix + "_extension" ).css( 'display', 'inherit' );
				$( "#" + this.fieldPrefix + "_LabelExtension" ).css( 'display', 'inherit' );
			}
		}
		this.changeExtValue = function() {
			this.extensionValue = $( "#" + this.fieldPrefix + "_extension" ).val();
			$( "#" + this.fieldPrefix ).val( this.extensionValue );
		};
		this.init();
	};
	
	// prototype
	StringRadio.prototype = {
		  constructor: StringRadio
	};
	// return module
	return StringRadio;
} )();

