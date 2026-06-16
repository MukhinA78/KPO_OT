/**
 * Компонент для редактирования/добавления записи справочника.
*/
import { Component, Input, Output, EventEmitter, ViewChild } from '@angular/core';
import { CommonModule } from "@angular/common";
import { FormsModule } from '@angular/forms';
import { MatSlideToggleModule } from '@angular/material/slide-toggle';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { MatTooltipModule } from '@angular/material/tooltip';

import { MatInputModule } from '@angular/material/input';
import { MatToolbarModule } from '@angular/material/toolbar';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import { MatPaginatorModule } from '@angular/material/paginator';
import { MatSelectModule } from '@angular/material/select';
import {CdkDrag, CdkDragHandle} from '@angular/cdk/drag-drop';

import { WindowService } from '../../services/windowService';
import { ControllerService } from '../../services/controllerService';
import { ModalMeessageService } from '../../services/modalMeessageService';

declare var $: any;
interface AttributeTypes {
  id: string;
  text: string;
}
interface AttributeDysplayTypes {
  id: number;
  text: string;
}
@Component({
  selector: 'app-modify-dictionary-attribute-dialog',
  imports: [
    MatIconModule,
    CommonModule,
    FormsModule,
    MatToolbarModule,
    MatButtonModule,
    MatInputModule,
    MatSlideToggleModule,
    MatProgressSpinnerModule,
    MatPaginatorModule,
    MatSelectModule, CdkDrag, CdkDragHandle, MatTooltipModule],
  templateUrl: './modify-dictionary-attribute-dialog.component.html',
  styleUrl: './modify-dictionary-attribute-dialog.component.css'
})

export class ModifyDictionaryAttributeDialog {

  @Input() title: string = '';
  @Input() isOpen: boolean = false;
  @Input() locales: any = null;
  @Input() locale: string = "";
  data:any = {};
  mode:string = "";
  workFinished: boolean = false;
  oldData:any = {};
  dictionaryTypes: AttributeTypes[] = [
      {id:"Integer", text:"Integer"},
      {id:"String", text:"String"},
      {id:"LongString", text:"LongString"},
      {id:"Date", text:"Date"},
      {id:"ObjectRef", text:"ObjectRef"},
      {id:"DictRef", text:"DictRef"},
      {id:"UserAndGroups", text:"UserAndGroups"}
  ];

  dictionaryDisplayTypes: AttributeDysplayTypes[] = [
      {id:0, text:"Show with field names"},
      {id:1, text:"Show with field dividers"}
  ];

  constructor(
    public windowService: WindowService, 
    public modalMeessageService: ModalMeessageService,
    public controllerService: ControllerService) {
    
  }

  @Output() closeEvent = new EventEmitter<void>();

  open(title:string, data:any, mode:string): Promise<any> {
    
    this.title = title;
    this.data = data;
    this.mode = mode;
    this.oldData = structuredClone(this.data);
    this.isOpen = true;
    this.workFinished = false;
    return this.init()
    .finally(() => {
      
      return new Promise((resolve, reject) => {

        return resolve(this.data);
      });
    })
  }

  init() {

    return new Promise((resolve, reject) => {

      var interval = setInterval(() => {

        if (this.workFinished == true) {

          clearInterval(interval);
          return resolve(this.data);
        }
      }, 100);
    });
  }

  save() {
    
    if (this.data.InternalAttrName == "") {

      this.modalMeessageService.info("Field [Internal Attribute Name] is required.");
      return;
    }
    for (let loc of this.locales) {

      if (this.data[`AttrName_${loc}`] == "") {

        this.modalMeessageService.info(`Field [Attribute Name [${loc}] is required.`);
        return;
      }
    }
    this.workFinished = true
    this.isOpen = false;
  }

  close() {

    this.data = structuredClone(this.oldData);
    this.workFinished = true
    this.isOpen = false;
  }
}