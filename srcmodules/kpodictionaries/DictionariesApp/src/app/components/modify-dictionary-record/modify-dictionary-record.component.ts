/**
 * Компонент для редактирования/добавления записи справочника.
*/
import { Component, Input, Output, EventEmitter } from '@angular/core';
import { CommonModule } from "@angular/common";
import { FormsModule } from '@angular/forms';
import { MatSlideToggleModule } from '@angular/material/slide-toggle';
import { MAT_FORM_FIELD_DEFAULT_OPTIONS, MatFormFieldModule } from "@angular/material/form-field";


import { MatInputModule } from '@angular/material/input';
import { MatToolbarModule } from '@angular/material/toolbar';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import { CdkDrag, CdkDragHandle } from '@angular/cdk/drag-drop';
import { MatTooltipModule } from '@angular/material/tooltip';

import { MatNativeDateModule, DateAdapter, MAT_DATE_LOCALE  } from '@angular/material/core';
import { MatDatepickerModule } from '@angular/material/datepicker';

import { WindowService } from '../../services/windowService';
import { ControllerService } from '../../services/controllerService';
import { ModalMeessageService } from '../../services/modalMeessageService';
import { DictionaryRefFieldComponent } from '../../components/dictionary-ref-field/dictionary-ref-field.component';
import { UseGroupFieldComponent } from '../user-group-field/user-group-field.component';
import { CustomDateAdapter } from '../date-adapters/CustomDateAdapter';
import moment from 'moment';

import * as _ from 'lodash';

declare var $: any;

@Component({
  selector: 'app-modify-dictionary-record',
  imports: [
    MatIconModule,
    CommonModule,
    FormsModule,
    MatToolbarModule,
    MatButtonModule,
    MatInputModule,
    MatSlideToggleModule,
    DictionaryRefFieldComponent,
    UseGroupFieldComponent, CdkDrag, CdkDragHandle, MatTooltipModule, MatDatepickerModule, MatNativeDateModule],
  providers: [{ provide: DateAdapter, useClass: CustomDateAdapter, deps: [MAT_DATE_LOCALE] }, {
    provide: MAT_FORM_FIELD_DEFAULT_OPTIONS,
    useValue: { subscriptSizing: 'dynamic' },
  }],
  templateUrl: './modify-dictionary-record.component.html',
  styleUrl: './modify-dictionary-record.component.css'
})

export class ModifyDictionaryRecordComponent {

  @Input() title: string = '';
  @Input() isOpen: boolean = false;
  @Input() dictionary: any = null;
  @Input() record: any = null;
  @Input() columns: any = null;
  @Input() columnsDef: any = null;
  @Input() pk: any = null;

  recordArray:any[] = [];
  workFinished: boolean = false;
  public dataChanged: boolean = false;
  type: string = "new";

  constructor(
    public windowService: WindowService, 
    public modalMeessageService: ModalMeessageService,
    public controllerService: ControllerService) {
    
  }

  @Output() closeEvent = new EventEmitter<void>();

  convertDate(eventValue:any) {
   
    return moment(eventValue).format("YYYY-MM-DD");
  }

  save() {
    
    let showInAttr, showInSearch, pkValue;
    // Подготавливаем данные для сохранения
    let attrsForSave = $.extend([], this.columnsDef.colRAWData);
    for (let rec of this.recordArray) {

      if (rec.InternalAttrName == "showInAttr") {
        
        showInAttr = (rec.value == 0 || rec.value == false) ? false : true;
      }

      if (rec.InternalAttrName == "showInSearch") {

        showInSearch = (rec.value == 0 || rec.value == false) ? false : true;
      }

      if (rec.InternalAttrName == this.pk) {

        pkValue = (this.type == "modify") ? rec.value : null;
      }

      for (let attr of attrsForSave) {
        
        if (attr.InternalAttrName == rec.InternalAttrName) {

          if (attr.InternalDataType == "UserAndGroups") {

            attr["attrDisplayValue"] = (rec.displayValue) ? rec.displayValue : rec.AttrDisplayValue;
          }
          attr["attrValue"] = rec.value;
        }
      }
    }

    let dataForSave = {
      "DictID": this.dictionary.id.toString(),
      "AttrsData": attrsForSave,
      "ShowRecordInSearch": showInSearch!.toString(),
      "ShowRecordInAttr": showInAttr!.toString()
    }
    
    console.log(dataForSave);
    this.modalMeessageService.process();
    return this.controllerService.saveDictionaryRecord(this.pk, pkValue, dataForSave)
    .then((res:any) => {
      if (!res.ok) {
        throw new Error(res.errMsg);
      }
      this.dataChanged = true;
      this.modalMeessageService.close();
      this.modalMeessageService.info("Data Successfully Saved.");
      this.close();
    })
    .catch((err:any) => {

      this.modalMeessageService.close();
      this.modalMeessageService.error(err)
    }).
    finally(()=>{

      this.workFinished = true;
    })
  }
  
  getPromiseStructure(data: any) {
    let res: any[] = [];
    for (let p of data.attrsStructure) {
      
      switch (p.InternalDataType) {
        case "DictRef":

          if (this.record && this.type != "new") {

            res.push(
              this.controllerService.getRecordDisplayValue(
                p.refDictId, this.record[p.InternalAttrName], p));
          } else {
            res.push(Promise.resolve(p));
          }
        break;
        case "UserAndGroups":
          
          this.record[p.InternalAttrName] = data.attrsValue[p.InternalAttrName]
          
          if (this.record && this.type != "new") {

            p.displayValue = this.record[p.InternalAttrName + "_DisplayAttrValue"];
            p['AttrDisplayValue'] = p.displayValue;
            
          }
          
          res.push(Promise.resolve(p));
        break;
        default:

          res.push(Promise.resolve(p));
        break;
      }
    }
    return res;
  }
  open(title:string, type:string): Promise<boolean> {

    this.title = title;
    this.isOpen = true;
    this.dataChanged = false;
    this.workFinished = false;
    this.recordArray = [];
    this.type = type;
    
    this.modalMeessageService.process();
    
    return this.controllerService.getDictionaryFieldsForUI(
      this.pk,
      (type=="modify" && this.record) ? this.record[this.pk] : undefined,
      this.dictionary.id.toString(), 
      this.dictionary.table_name)
    .then((res:any) => {

      let adata = res.data;
      return Promise.all( this.getPromiseStructure(adata))
      .then((structure)=>{
        for(let rec of structure) {

          if (!rec.ID) {

            continue;
          }
          
          rec.value = adata.attrsValue[rec.InternalAttrName];
          this.recordArray.push(rec);
        }
        this.recordArray.push({
          InternalAttrName:"showInAttr",
          DisplayAttrName: "Show In Attribute",
          InternalDataType: "boolean",
          value: adata.attrsValue.showInAttr
        });
        this.recordArray.push({
          InternalAttrName:"showInSearch",
          DisplayAttrName: "Show In Search",
          InternalDataType: "boolean",
          value: adata.attrsValue.showInSearch
        });
      })
    })
    .catch((err:any) => {
    })
    .finally(() => {
      this.modalMeessageService.close();
      return new Promise((resolve, reject) => {

        var interval = setInterval(() => {
          if (this.workFinished == true) {

            clearInterval(interval);
            return resolve(this.dataChanged);
          }
        }, 100);
      });
    })
  }

  clearField(rec:any) {

    rec.value = null;
  }

  close() {
    this.workFinished = true
    this.isOpen = false;
  }
}
