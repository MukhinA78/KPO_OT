
Ext.define('Ext.ux.DateTime', {
    extend:'Ext.form.FieldContainer',
    alias: 'widget.xdatetime',
	xtype: 'datetime',
	cls:'datetime',
    requires: [
        'Ext.form.field.Date',
        'Ext.form.field.Time'
    ],
    mixins:{  
		// фактически это нужно только для form.getForm().getFields()	
        field:'Ext.form.field.Field'
    },
    editing: false,    
    //configurables
    combineErrors: true,
    msgTarget: 'under',    
   // layout: 'hbox',
    readOnly: false,
	originalValue:undefined,
    /**
     * @cfg {String} dateFormat
     * Convenience config for specifying the format of the date portion.
     * This value is overridden if format is specified in the dateConfig.
     * The default is 'Y-m-d'
     */
    dateFormat: 'd.m.Y',
    
    /**
     * @cfg {String} dateTimeFormat
     * An optional format used in place of {@link #dateFormat} and {@link timeFormat} to 
     * allow support for combined formatting, such as enoch, when calling 
     * {@link #getSubmitValue} and {@link setValue}.
     */
    
    /**
     * @cfg {String} timeFormat
     * Convenience config for specifying the format of the time portion.
     * This value is overridden if format is specified in the timeConfig. 
     * The default is 'H:i:s'
     */
    timeFormat: 'H:i',
	format: '',
	hourFormat: 'H',
	minuteFormat: 'i',
    /**
     * @cfg {Object} dateConfig
     * Additional config options for the date field.
     */
    dateConfig:{},
    /**
     * @cfg {Object} timeConfig
     * Additional config options for the time field.
     */
    timeConfig:{},

    
    // properties
    
    dateValue: null, // Holds the actual date
    /**
     * @property dateField
     * @type Ext.form.field.Date
     */
	rand: 0,
	oldRand: 0,
    dateField: null,
    /**
     * @property timeField
     * @type Ext.form.field.Time
     */
    timeField: null,
	focus1: false,
	focus2: false,
	focus3: false,
    initComponent: function(){
        var me = this,
            i = 0,
            key,
            tab;  
		me.record = me.initialConfig.record;
		me.items = [
				{
				xtype:'panel',
				layout:'hbox',
				bodyPadding:5,
				border:0,
				flex:1,
				items:[
                Ext.apply({
                    format:me.dateFormat,
                    flex:1,
					itemId: 'dateField',
					allowBlank: me.allowBlank,
					blankText: me.blankText,
                    isFormField:false, //exclude from field query's
					plugins: [new Ext.ux.InputTextMask('99.99.9999', true)],
					//selectOnFocus: true,
                    submitValue:false,
                    validateOnChange: false,
                    xtype: 'DateBeforeBlur',
					startDay: 1,
					trigger2Cls:'x-form-date-trigger',
					trigger1Cls:'x-form-clear-trigger',
					onTrigger1Click:function(){
						this.setValue(undefined);
						me.hourField.setValue(0);
						me.minuteField.setValue(0);
					}
                },me.dateConfig),
                
                Ext.apply({
                    format:me.hourFormat,
                    width: 50,
					//flex:1,
					maxValue: 23,
					minValue: 0,
					value: 0,
					itemId: 'hourField',
                    isFormField:false, //exclude from field query's
                    submitValue:false,
                    xtype: 'numberfield'
                },me.timeConfig),
				
				Ext.apply({
                    format:me.minuteFormat,
					width: 50,
					//flex:1,
					maxValue: 59, //ivlev
					minValue: 0,
					step: 5,
					value: 0,
					itemId: 'minuteField',
                    isFormField:false, //exclude from field query's
                    submitValue:false,
                    xtype: 'numberfield'
                },me.timeConfig)
            ]}];
		me.format = me.dateFormat + ' ' + me.timeFormat;
        me.callParent();
        me.dateField = me.down('datefield');
        me.hourField = me.down('#hourField');
		me.minuteField = me.down('#minuteField');
		
		me.mon(me.dateField,{
			'change':function(a,b,c,d,e){
				if(a.isValid()){
					me.fireEvent('change',me, a,b,c,d,e);
				}
			}
		})
		me.mon(me, {
			'focus': function(){
				me.dateField.focus();
            }
		});
		
        //me.initField();
		//console.log(me)
		 me.dateField.getPicker().todayBtn.addListener( 'click',function(){ //ivlev
			me.setValue(new Date());
		 });
    },
	setCaretPosition: function (elem, caretPos) {
		//var elem = document.getElementById(elemId);

		if(elem != null) {
			if(elem.createTextRange) {
				var range = elem.createTextRange();
				range.move('character', caretPos);
				range.select();
			}
			else {
				if(elem.selectionStart) {
					elem.focus();
					elem.setSelectionRange(caretPos, caretPos);
				}
				else
					elem.focus();
			}
		}
	},

    // private
    beforeDestroy: function(){
        Ext.destroy(this.fieldCt);
        this.callParent(arguments);
    },
    
    // private
    delegateFn: function(fn){
        this.items.each(function(item){
            if (item[fn]) {
                item[fn]();
            }
        });
    },
    
    // inherited docs
    getErrors: function(){
        return [].concat(this.dateField.getErrors()).concat(this.hourField.getErrors()).concat(this.minuteField.getErrors());
    },
    
    getFormat: function(){
        var df = this.dateField,
            tf = this.hourField,
			mf = this.minuteField;
        return ((df.submitFormat || df.format) + " " + (tf.submitFormat || tf.format) + ":" + (mf.submitFormat || mf.format));
    },
    
	formatTime: function(value){
		if(value.length == 1){
			return '0' + value;
		} else if(value.length == 1){
			return '00';
		} else {
			return value;
		}
	},
    /**
     * @return {Date}
     */
    getValue: function(){
        var me = this,
            value = null,
            date = me.dateField.getSubmitValue(),
            time = me.formatTime(me.hourField.getSubmitValue()) + ':' + me.formatTime(me.minuteField.getSubmitValue()),
            format;

        if (date){
            if (time){
                format = me.getFormat();
                value = Ext.Date.parse(date + ' ' + time, format);
				
            } else {   
                value = me.dateField.getValue();
            }
        }
        return (value === null || value === undefined)? '': value;
    },
    isDirty : function(){
        if(this.rendered && !this.disabled) {
            if( this.dateField.isDirty() || this.hourField.isDirty() || this.minuteField.isDirty()){
				//console.log(this.dateField.isDirty(),this.hourField.isDirty(),this.minuteField.isDirty());
				//console.log('originalValue',(this.originalValue==this.getValue()));
				//console.log('getValue()',)
				return true
			};
        }
        return false;
    },
    
    // private
    onDisable : function(){
       // this.delegateFn('disable');
		me = this
		me.dateField.disable();
	   	me.hourField.disable();
		me.minuteField.disable();
    },
    
    // private
    onEnable : function(){
        this.delegateFn('enable');
    },
    
    
    // inherited docs
    reset : function(){
        this.delegateFn('reset');
    },
    
    //@inheritdoc
    resetOriginalValue: function(){
        this.dateField.resetOriginalValue();
        this.hourField.resetOriginalValue();
		this.minuteField.resetOriginalValue();
    },
    isValid: function(){
		if( this.dateField.isValid() && this.hourField.isValid() && this.minuteField.isValid()){
			return true;
		}
	},
    setValue: function(value){
        var format;
        var hour;
		var minute;
        if (Ext.isString(value)){
            format = this.dateTimeFormat || this.getFormat();
            value = Ext.Date.parse(value, format); 
        }
		hour = Ext.Date.format(value, this.hourFormat);
		minute = Ext.Date.format(value, this.minuteFormat);
		if(!hour){
			hour = 0;
		}
		if(!minute){
			minute = 0;
		}
		this.dateField.setValue(value);
        this.hourField.setValue(hour);
		this.minuteField.setValue(minute);
    }
});

Ext.define('Ext.form.field.DateBeforeBlur', {
	extend:'Ext.form.field.Date',
	xtype: 'DateBeforeBlur',
	initComponent : function(){
        var me = this;
		me.addEvents(
            'beforeBlur'
        );
        me.callParent();
    },
	    beforeBlur : function(){
        var me = this,
            v = me.parseDate(me.getRawValue()),
            focusTask = me.focusTask;
		me.fireEvent('beforeBlur', me, undefined);
        if (focusTask) {
            focusTask.cancel();
        }

        if (v) {
            me.setValue(v);
        }
    }
});
//eo file