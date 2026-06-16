/**
 * Компонент для редактирования/добавления записи справочника.
*/
import { Component, Input, Output, EventEmitter, ViewChild } from '@angular/core';
import { CommonModule } from "@angular/common";
import { FormsModule } from '@angular/forms';
import { MatSlideToggleModule } from '@angular/material/slide-toggle';
import { MatTableDataSource, MatTableModule } from '@angular/material/table';
import { MAT_FORM_FIELD_DEFAULT_OPTIONS, MatFormFieldModule } from "@angular/material/form-field";

import { MatInputModule } from '@angular/material/input';
import { MatToolbarModule } from '@angular/material/toolbar';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import { MatSelectModule } from '@angular/material/select';
import { CdkDrag, CdkDragHandle } from '@angular/cdk/drag-drop';
import { MatTooltipModule } from '@angular/material/tooltip';

import { WindowService } from '../../services/windowService';
import { ControllerService } from '../../services/controllerService';
import { ModalMeessageService } from '../../services/modalMeessageService';
import { CascadeMainDictionaryField } from '../../components/cascade-main-dictionary-field/cascade-main-dictionary-field.component';
import { SelectDictionaryDialogComponent } from '../../components/select-dictionary-dialog/select-dictionary-dialog.component';

declare var $: any;
import * as _ from 'lodash';

interface DictionaryTypes {
  id: number;
  text: string;
}

@Component({
  selector: 'app-modify-dictionary-cascade-structure',
  imports: [
    MatFormFieldModule,
    MatIconModule,
    CommonModule,
    FormsModule,
    MatToolbarModule,
    MatButtonModule,
    MatInputModule,
    MatSlideToggleModule,
    MatTableModule,
    MatSelectModule,
    CascadeMainDictionaryField,
    SelectDictionaryDialogComponent, CdkDrag, CdkDragHandle, MatTooltipModule],
  providers: [{
    provide: MAT_FORM_FIELD_DEFAULT_OPTIONS,
    useValue: { subscriptSizing: 'dynamic' },
  }],
  templateUrl: './modify-dictionary-cascade-structure.component.html',
  styleUrl: './modify-dictionary-cascade-structure.component.css'
})

export class ModifyDictionaryCascadeStructureComponent {

  @Input() title: string = '';
  @Input() isOpen: boolean = false;
  @Input() dictionary: any = null;
  @Input() pk: any = null;

  @ViewChild('selectDictionaryDialog') selectDictionaryDialogComponent: SelectDictionaryDialogComponent;
  
  mainDictionaries: any[] = [];
  workFinished: boolean = false;
  public dataChanged: boolean = false;

  constructor(
    public windowService: WindowService, 
    public modalMeessageService: ModalMeessageService,
    public controllerService: ControllerService) {
    
  }

  @Output() closeEvent = new EventEmitter<void>();
  
  trackByIndex(index: number, item: any): number {
    return index; // Tracking by index
  }

  open(title:string): Promise<boolean> {

    this.title = `${title}: ${this.dictionary.dysplay_name}`;
    this.isOpen = true;
    this.dataChanged = false;
    this.workFinished = false;

    return this.init()
    .finally(() => {
      console.log(this.mainDictionaries);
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

  addPrimaryDictionary() {

    this.selectDictionaryDialogComponent.open("Select Dictionary")
    .then(res=>{
      if (res && res.ID) {

        this.mainDictionaries.push({
          AndOr: "AND",
          DictName: res.DisplayName__en_US,
          ID:res.ID,
          Order: this.mainDictionaries.length + 1,
          SecondaryDictID:null,
          filters:[]
        })
      }
    })
  }
  
  save() {
    
    this.modalMeessageService.process();
    // Сначала сохраняем структуру (без фильтров)
    let structureData = [];
    let promiseFiltersData = [];
    for (let d of this.mainDictionaries) {

      if (d.filters.length > 0) {

        let struct = structuredClone(d.filters[0])
        struct.AndOr = d.AndOr;
        structureData.push(struct);
        let filter = structuredClone(d.filters[0]); // Чтобы избежать циклических ссылок, клонируем.
        filter['conditions'] = [];
        for (let f of d.filters) {

          filter['conditions'].push(structuredClone(f));
        }

        promiseFiltersData.push(this.controllerService.saveCascadeFilter(JSON.stringify(filter)));
      }
    }
    
    return this.controllerService.saveCascadeStructure(
        this.dictionary.id,
        JSON.stringify(structureData))
    .then((res:any) => {
      // Структура успешно сохранена.
      // Теперь сохраняем фильтры
      return Promise.all(promiseFiltersData)
      .then((filtersRes:any) => {
        this.modalMeessageService.close();
        this.modalMeessageService.info("Data successfully saved.");
      })
    })
    .catch((err:any)=>{
      console.log(err.message);
      this.modalMeessageService.close();
      this.modalMeessageService.info(`Error ${err.message}`);
    })
  }
  
  init() {
    
    this.modalMeessageService.process();
    return this.controllerService.getMainDictionaries(this.dictionary.id)
    .then((res:any) => {

      this.modalMeessageService.close();
      if (!res.ok) {

        throw new Error(res.errMsg);
      }

      this.mainDictionaries = res.data;
      let promiseArray = [];
      for (let d of this.mainDictionaries) {
        promiseArray.push(this.controllerService.getCascadeFilters(d.ID, d.SecondaryDictID));
      }
      return Promise.all(promiseArray).then((filters) => {
        
        for (let i = 0; i < this.mainDictionaries.length; i++) {

          let d = this.mainDictionaries[ i ];
          for (let f of filters) {
            if (f.ok && d.ID == f.data[0].PrimaryDictID) {

              this.mainDictionaries[ i ]["filters"] = f.data;
            }
          }
        }
        return Promise.resolve(true);
      });
    })
    .catch((err:any) => {
      
      this.modalMeessageService.close();
      this.modalMeessageService.error(err.message);
    });
  }

  close() {
    this.workFinished = true
    this.isOpen = false;
  }
}
