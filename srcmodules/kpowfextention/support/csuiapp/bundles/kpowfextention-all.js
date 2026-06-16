/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('workflow/widgets/workitem/workitem/impl/footer.view',['csui/lib/marionette'], function (Marionette) {
  'use strict';
  var ButtonView = Marionette.ItemView.extend({

    tagName: 'button',

    className: 'binf-btn',

    template: false,

    triggers: {
      'click': 'click'
    },

    constructor: function ButtonView(options) {
      Marionette.View.prototype.constructor.apply(this, arguments);
    },

    onRender: function () {
      var button     = this.$el,
          attributes = this.model.attributes;
      button.text(attributes.label);

      if (attributes.id === "standard-Review") {
        button.addClass(attributes['default'] ? 'binf-btn-primary' : 'binf-btn-default-review');
      }

      button.addClass(attributes['default'] ? 'binf-btn-primary' : 'binf-btn-default');

      if (attributes.toolTip) {
        button.attr('title', attributes.toolTip);
      }
      if (attributes.separate) {
        button.addClass('cs-separate');
      }
      this.updateButton(attributes);
    },

    updateButton: function (attributes) {
      var $button = this.$el;
      attributes || (attributes = {});
      if (attributes.hidden !== undefined) {
        if (attributes.hidden) {
          $button.addClass('binf-hidden');
        } else {
          $button.removeClass('binf-hidden');
        }
      }
      if (attributes.disabled !== undefined) {
        $button.prop('disabled', attributes.disabled);
      }
    }
  });
  var FooterView = Marionette.CollectionView.extend({

    childView: ButtonView,

    constructor: function FooterView(options) {
      Marionette.CollectionView.prototype.constructor.apply(this, arguments);

    },
    onDomRefresh: function () {
      this.children.each(function (buttonView) {
        buttonView.trigger('dom:refresh');
      });
    },

    getButtons: function () {
      return this.children.toArray();
    },

    updateButton: function (id, attributes) {
      var button = this.collection.get(id);
      if (button) {
        this.children
            .findByModel(button)
            .updateButton(attributes);
      } else {
        ButtonView.updateButton(this.$('[data-cs-id="' + id + '"]'), attributes);
      }
    }

  });

  return FooterView;
});

/* Copyright (c) 2016-2017  OpenText Corp. All Rights Reserved. */

csui.define('workflow/utils/workitem.extension.controller',[
  'csui/lib/underscore',
  'csui/lib/jquery',
  'csui/lib/backbone',
  'csui/utils/log'
], function (_, $, Backbone, log) {
  'use strict';
  function WorkItemExtensionController(options) {
    this.context = options.context;
  }
  _.extend(WorkItemExtensionController.prototype, {
    initialize: function () {},
    validate: function (type, sub_type) {
      return false;
    },
    execute: function (options) {
      var deferred = $.Deferred();
      deferred.resolve();
      return deferred.promise();
    },
    executeAction: function (options) {
      var deferred = $.Deferred();
      deferred.resolve();
      return deferred.promise();
    },
    customizeFooter: function (options) {
      var deferred = $.Deferred();
      deferred.resolve();
      return deferred.promise();
    }
  });

  WorkItemExtensionController.extend = Backbone.Model.extend;
  WorkItemExtensionController.ExtensionPoints = {
    AddSidebar: 1,
    AddForm: 2,
    FullView: 3
  };

  return WorkItemExtensionController;
});

csui.define('kpowfextention/nls/lang',{
    // Always load the root bundle for the default locale (en-us)
    "root": true,
    // Do not load English locale bundle provided by the root bundle
    "en-us": false,
    "en": false
});
csui.define('kpowfextention/nls/root/lang',{
    ErrorMessage: "An error has occurred. Please contact the administrator.",
    wfCustomButtonDefaultSuccessMessage: "Completed successfuly."  
});

csui.define('kpowfextention/utils/loader',[
    /* require */ 'require',
    /* $ */ 'csui/lib/jquery'],
    //набор функций для работы c глобальгым лоадером blockingView обьекта perspectivePanelView
function (require, $) {

    return {
        showLoader: function (context) {
            var perspectivePanelView = context.perspective && context.perspective.perspectivePanelView;
            var loader = $('.load-container').eq(0); 
            if(perspectivePanelView && perspectivePanelView.blockActions){
                perspectivePanelView.blockActions();  // Используем глобальгый лоадер blockingView обьекта perspectivePanelView
                return true;
            }else if(loader){
                loader.removeClass('binf-hidden'); // Используем селектор в случае отсутствия blockingView обьекта perspectivePanelView
                return true;
            }    
            return false;
        },
        hideLoader: function (context) {
            var perspectivePanelView = context.perspective && context.perspective.perspectivePanelView;
            var loader = $('.load-container').eq(0);
            if(perspectivePanelView && perspectivePanelView.unblockActions){
                perspectivePanelView.unblockActions(); // Используем глобальгый лоадер blockingView обьекта perspectivePanelView
                return true;
            }else if(loader){
                loader.addClass('binf-hidden'); // Используем селектор в случае отсутствия blockingView обьекта perspectivePanelView
                return true;
            }               
            return false;
        }
    }

});

csui.define('css!kpowfextention/controllers/taskfooter.extension',[],function(){});
csui.define('kpowfextention/controllers/taskfooter.extension.controller',[
    /* _ */'csui/lib/underscore',
    /* $ */'csui/lib/jquery',
    /* Backbone */'csui/lib/backbone',
    /* GlobalMessage */'csui/controls/globalmessage/globalmessage',
    /* FooterView */'workflow/widgets/workitem/workitem/impl/footer.view',
    /* WorkItemExtensionController */'workflow/utils/workitem.extension.controller',
   'i18n!kpowfextention/nls/lang',
   'kpowfextention/utils/loader',
   'css!kpowfextention/controllers/taskfooter.extension'

  ], function (_, $, Backbone, GlobalMessage, FooterView,  WorkItemExtensionController, lang, loader) { 
    'use strict';    
    var FormExtensionController = WorkItemExtensionController.extend({
      type: 101,
      sub_type: 1,
  
      constructor: function (attributes, options) {
        WorkItemExtensionController.prototype.constructor.apply(this, arguments);
  
        options || (options = {});
  
        this.context = attributes.context;
      },
      
      customizeFooter: function (options) {
        var deferred = $.Deferred();
        var task = options.model.get('task');
        var workId = options.model.get('process_id');
        var subWorkId = options.model.get('subprocess_id');
        var taskId = options.model.get('task_id');
        var buttons = options.buttons;
        var addReplyButtonIndexes = []
        var addReplyButtonView
        var customButtons = options.model.get('custom_buttons'); 
        var controller = this;        

        var connector = options.model.connector                
       
        if (!_.isUndefined(task) && (task.type === 1) && (task.sub_type === 101 || task.sub_type === 104)
             && !_.isUndefined(customButtons) && customButtons.length > 0) {

          for(var i=customButtons.length-1; i>=0; i--){
            
            if(customButtons[i].Text !== ''){
              var button  = {
                id: 'custom-button' + i,
                label: customButtons[i].Text,
                toolTip: customButtons[i].Text,
                default: true         
              }
              
              buttons = _.union([button], buttons);
              addReplyButtonIndexes.push({customButtonIndex: i}); 
            }

        }

        if(addReplyButtonIndexes.length === 0){
          deferred.resolve();
          return deferred.promise();
        }

        for (var j = 0; j < buttons.length; j++) {
          for (var k = 0; k < addReplyButtonIndexes.length; k++) {
            if (buttons[j].id == ('custom-button'+addReplyButtonIndexes[k].customButtonIndex)) {
              addReplyButtonIndexes[k].buttonIndex = j; 
            }
          }          
        }
        
        var footerView = new FooterView({
            collection: new Backbone.Collection(buttons)
        });

        setTimeout(_.bind(function () {
            deferred.resolve({
              scope: 'custom',
              view: footerView
            });

            var checkBtns = footerView.getButtons()                            

            for(var k=0; k<addReplyButtonIndexes.length; k++){                
                addReplyButtonView = footerView.getButtons()[addReplyButtonIndexes[k].buttonIndex];
                addReplyButtonView.$el.off();
                addReplyButtonView.$el.attr('data-index',k);                               
                addReplyButtonView.$el.click( function(e) {
                    $('.binf-btn-primary').attr('disabled', 'disabled');                    
                    var index = $(this).attr('data-index');
                    loader.showLoader(controller.context);
                    var data;
                    var ajaxOptions = {
                      type: 'GET',                                           
                      dataType: "json"
                    };                    
                    var settings = customButtons[addReplyButtonIndexes[index].customButtonIndex]; 
                    if(settings.Action){
                      ajaxOptions.url = connector.connection.url.replace('v1', 'v2\\') + settings.Action;
                      ajaxOptions.data = {
                        'workId': workId, 
                        'subWorkId': subWorkId, 
                        'taskId':taskId           
                      };
                    } 
                    else{
                      ajaxOptions.url = connector.connection.url.replace('/api/v1', '');
                      ajaxOptions.data = {
                        'func':  settings.Func,
                        'workId': workId, 
                        'subWorkId': subWorkId, 
                        'taskId':taskId           
                      };                       
                    }  

                    $.ajax(ajaxOptions)
                    .then(function(responce){
                        var ok = responce.ok || responce.OK;
                        var message = ok ? lang.wfCustomButtonDefaultSuccessMessage : lang.ErrorMessage;    
                        if(ok && responce.message) {
                            message = responce.message
                        }
                        if(!ok && responce.errMsg) {
                          message = responce.errMsg
                        }                                                                 
                        loader.hideLoader(controller.context);
                        GlobalMessage.showMessage(ok ? 'success' : 'error', message);
                        $('.binf-btn-primary').removeAttr('disabled');
                    },
                    function(reason){                       
                            console.log(reason);
                            loader.hideLoader(controller.context);
                            var errorMessage = lang.ErrorMessage;                                     
                            GlobalMessage.showMessage('error', errorMessage);
                            $('.binf-btn-primary').removeAttr('disabled');
                        }
                    )                    
                });
            }
          }, this), 100);
     }
     else{
        deferred.resolve();
     }
     
     return deferred.promise();
    }
  
    })
  
    return FormExtensionController;
  });
// Placeholder for the build target file; the name must be the same,
// include public modules from this component

csui.define('bundles/kpowfextention-all',[
  // add public files for this module here
  'kpowfextention/controllers/taskfooter.extension.controller'
], {});

csui.require([
  'require',
  'css'
], function (require, css) {
  // Load the bundle-specific stylesheet
  css.styleLoad(require, 'kpowfextention/bundles/kpowfextention-all');
});
