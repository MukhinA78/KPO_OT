/**
 * @class Ext.ux.form.field.DateTime
 * @extends Ext.form.FieldContainer
 * @version 0.4 (November 5th, 2012)
 * @author Ext Example Class: Ext.calendar.form.field.DateRange
 * @author [atian25](http://www.sencha.com/forum/member.php?51682-atian25)
 * @author [ontho](http://www.sencha.com/forum/member.php?285806-ontho)
 * @author [jakob.ketterl](http://www.sencha.com/forum/member.php?25102-jakob.ketterl)
 * [Forum Thread](http://www.sencha.com/forum/showthread.php?134345-Ext.ux.form.field.DateTime)
 */
Ext.define('Ext.ux.MoreCombobox', {
    extend:'Ext.ux.MoreFields',
	xtype: 'morecombobox',
    editing: false,    
    //configurables
    combineErrors: true,
    msgTarget: 'under',    
    layout: 'hbox',
    readOnly: false,
	originalValue:undefined,
	fields: [],
	// будет ссылка на сел модель грида, для операция с дом
    gridModel: undefined,
	initComponent: function(){
        var me = this,
            i = 0,
            key,
            tab;  
		me.fields = [];
		me.valueId = [];
		me.extraId = me.itemId;	
		//console.log(me)
		me.store = me.initialConfig.store;
		me.valueId = me.initialConfig.valueId;
		//console.log(me.valueId)
		var field = Ext.apply({
                    format:me.dateFormat,
                    flex:1,
					itemId: 'mainFieldC' + me.extraId,
                    isFormField: false, //exclude from field query's
					//selectOnFocus: true,
					queryMode: (me.initialConfig.queryMode) ? me.initialConfig.queryMode : 'local',
					minChars: (me.initialConfig.minChars) ? me.initialConfig.minChars : 0,
					displayField: 'name',
					valueField: 'id',
					allowBlank: me.allowBlank,
					blankText: me.blankText,
                    submitValue:false,
                    validateOnChange: false,
					store: me.store,
					anyMatch: me.anyMatch,
				    xtype: 'sscombobox',	
					listeners:{
							change: function(that, newValue, oldValue, eOpts){
								
								me.fireEvent("change")
							}
					}
                },me.dateConfig);
				
		
		var button = Ext.apply({
                    format:me.hourFormat,
					text: '',
					icon: '/img/sscaseappearance/css/images/plus.png',
					itemId: 'addFieldC' + me.extraId,
					tabIndex: -1,
					width: 22,
					style: 'margin: 0px 0px 0 2px;',
                    isFormField:false, //exclude from field query's
                    listeners: {
                        'click': function(){
                            me.mayAddFieldQuery();
							
							me.fireEvent("change")	
							
                        },
						scope: me
                    },
                    xtype: 'button'
                },me.timeConfig);
			
        Ext.apply(me,
			me.wrapObj(field, button)
		);
		me.isInited = true;
        me.callParent();
		
		me.mainField = me.down('#mainFieldC' + me.extraId);
		me.addButton = me.down('#addFieldC' + me.extraId);
		
		// наше основное поле всегда будет первым в массиве полей
		me.fields[0] = me.mainField;
		me.panel = me.down('#outerPanel' + me.extraId);
		//console.log(me.fields,field,me.mainField)
    },
	createField: function(setValue){
		var me = this;
		//return Ext.create('Ext.form.field.ComboBox', {
		var newfield = Ext.create('SSCombobox', { 
                    flex:1,
					width: '100%',
					padding: '10 0 0 0',
					//record: me.record,
					queryMode: (me.initialConfig.queryMode) ? me.initialConfig.queryMode : 'local',
					minChars: (me.initialConfig.minChars) ? me.initialConfig.minChars : 0,
					displayField: 'name',
					valueField: 'id',
                    submitValue:false,
					anyMatch: me.anyMatch, 
					value: (setValue)? setValue: '',
					store: me.store,
					listeners:{
							change: function(that, newValue, oldValue, eOpts){
								//console.log(' nw=',newValue,' ow=',oldValue,eOpts)
								
								me.fireEvent("change")
							}
					}
                });
		return newfield
	},
	setValueIds: function(valuesIds){

		var me = this;
		if (valuesIds){
		
			for(var i=0;i<me.fields.length;i++){
				me.fields[i].valueId = valuesIds[i]
				me.fields[i].wasValid = true
			}
		}
	},
	getValue: function(){
		var me = this;
		var array = [];
		me.valueId = [];
		var value;
		me.store.clearFilter();
		Ext.each(me.fields, function(item){
		
			value = item.getValue()
			if(value){
			
				var valueId = item.valueId;
				if (valueId){

					me.valueId[me.valueId.length] = valueId
					array[array.length] = item.rawValue;
						
				}else{
					valueId = item.findRec(value);
					if (valueId){
						me.valueId[me.valueId.length] = valueId.data.id;
						array[array.length] = valueId.data.name;
					}
				}
			}
		});
		try{
			me.record.set({'valueId': me.valueId});
		}catch(ex){
		}
		return array;
    },
	getValueIds: function(){
		var me = this;
		var array = [];
		me.valueId = [];
		var value;
		me.store.clearFilter();
		Ext.each(me.fields, function(item){
		
			value = item.getValue()
			if(value){
			
				var valueId = item.valueId;
				if (valueId){

					me.valueId[me.valueId.length] = valueId
					array[array.length] = valueId;
						
				}else{
					valueId = item.findRec(value);
					if (valueId){
						me.valueId[me.valueId.length] = valueId.data.id;
						array[array.length] = valueId.data.id;
					}
				}
			}
		});
		try{
			me.record.set({'valueId': me.valueId});
		}catch(ex){
		}
		return array;
    },
	getStore:function(){
		var me = this
		return me.mainField.getStore()
	}
});

//eo file