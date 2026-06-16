/**
 * Makes a ComboBox have a twin trigger that is used to clear the value from the field.
 * User listener 'clear' to do something.
 *
 * @author Michael Giddens & help from Animal, jSakalos, Jack
 * http://extjs.com/forum/showthread.php?p=76130
 *
 * @history 2007-10-21 jvs
 * Combobox Mod for Ext 2.0
 */
 
Ext.define('Ext.ux.TwinComboBox',{
		extend: 'Ext.form.field.ComboBox',
        initComponent : Ext.form.TwinTriggerField.prototype.initComponent
    ,    getTrigger : Ext.form.TwinTriggerField.prototype.getTrigger
    ,    initTrigger    : Ext.form.TwinTriggerField.prototype.initTrigger
    ,    trigger1Class    :    'x-form-clear-trigger'
    ,    hideTrigger1 : true
//    ,    onTrigger2Click : Ext.form.ComboBox.prototype.onTriggerClick // Not sure if needed ???
//    ,    hideTrigger2: Ext.form.ComboBox.prototype.hideTrigger      // Does not map hideTrigger ???

//    , reset : Ext.form.Field.prototype.reset.createSequence(function(){
//        this.triggers[0].hide();
//        })
    
//    , onViewClick :    Ext.form.ComboBox.prototype.onViewClick.createSequence(function(){
//        this.triggers[0].show(); // Added to show trigger
//        })
/*    
  , onTrigger2Click : function(){
            this.onTriggerClick();
        }

  , onTrigger1Click : function(){
            this.clearValue();
            this.triggers[0].hide();
      this.fireEvent('clear', this);
      }
  */      
});