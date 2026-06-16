/**
 * Компонент для редактирования/добавления записи справочника.
*/
import { Component, Input, Output, EventEmitter, ViewChild } from '@angular/core';
import { CommonModule } from "@angular/common";
import { FormsModule } from '@angular/forms';
import { MatSlideToggleModule } from '@angular/material/slide-toggle';
import { MatTableDataSource, MatTableModule } from '@angular/material/table';
import { SelectionModel } from '@angular/cdk/collections';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';

import { MatInputModule } from '@angular/material/input';
import { MatToolbarModule } from '@angular/material/toolbar';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import {CdkDrag, CdkDragHandle} from '@angular/cdk/drag-drop';
import { MatTooltipModule } from '@angular/material/tooltip';

import { WindowService } from '../../services/windowService';
import { ControllerService } from '../../services/controllerService';
import { ModalMeessageService } from '../../services/modalMeessageService';

declare var $: any;

@Component({
  selector: 'app-select-dictionary-dialog',
  imports: [
    MatIconModule,
    CommonModule,
    FormsModule,
    MatToolbarModule,
    MatButtonModule,
    MatInputModule,
    MatSlideToggleModule,
    MatTableModule,
    MatProgressSpinnerModule, CdkDrag, CdkDragHandle, MatTooltipModule],
  templateUrl: './select-dictionary-dialog.component.html',
  styleUrl: './select-dictionary-dialog.component.css'
})
export class SelectDictionaryDialogComponent {

  @Input() title: string = '';
  @Input() isOpen: boolean = false;
  @Input() dictionary: any = null;

  filterValue:string = "";

  resourcesLoaded:boolean = false;
  dictionariesDataSource:any = new MatTableDataSource<any>();
  displayedDicrionariesColumns: string[] = ['icon','DisplayName__en_US'];
  workFinished: boolean = false;
  public dataChanged: boolean = false;
  selection = new SelectionModel<any>(false, []);
  returnedDictionaty:any = {};

  constructor(
    public windowService: WindowService, 
    public modalMeessageService: ModalMeessageService,
    public controllerService: ControllerService) {
    
  }

  @Output() closeEvent = new EventEmitter<void>();

  open(title:string): Promise<any> {

    this.returnedDictionaty= {};
    this.title = title;
    this.isOpen = true;
    this.dataChanged = false;
    this.workFinished = false;
    this.dictionariesDataSource.data  = [];
    this.filterValue = "";
    return this.init()

    .finally(() => {
      this.modalMeessageService.close();
      return new Promise((resolve, reject) => {

        return resolve(this.returnedDictionaty);
      });
    })
  }

  applyFilter(event: any) {
   
    this.dictionariesDataSource.filter = event.target.value;
    this.selection = new SelectionModel<any>(false, []);
  }

  init() {

    this.modalMeessageService.process();
    return this.controllerService.getDictionaries()
      .then((res:any) => {
        console.log(res);
        this.dictionariesDataSource.data = res.data;
        this.modalMeessageService.close();
        return new Promise((resolve, reject) => {

          var interval = setInterval(() => {
            if (this.workFinished == true) {

              clearInterval(interval);
              return resolve(this.returnedDictionaty);
            }
          }, 100);
        });
      })
      .catch((err:any) => {
        this.modalMeessageService.close();
        this.modalMeessageService.error(err.message);
      });
  }

  select() {

    if (!this.selection.isEmpty()) {

      this.workFinished = true;
      this.returnedDictionaty = this.selection.selected[0];
      this.close();
    } else {

      this.modalMeessageService.error("No directory entry selected.");
      return;
    }
  }

  close() {
    
    this.workFinished = true
    this.isOpen = false;
  }
}
