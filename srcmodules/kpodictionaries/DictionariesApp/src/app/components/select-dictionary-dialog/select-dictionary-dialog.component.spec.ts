import { ComponentFixture, TestBed } from '@angular/core/testing';

import { SelectDictionaryDialogComponent } from './select-dictionary-dialog.component';

describe('SelectDictionaryDialogComponent', () => {
  let component: SelectDictionaryDialogComponent;
  let fixture: ComponentFixture<SelectDictionaryDialogComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SelectDictionaryDialogComponent]
    })
    .compileComponents();

    fixture = TestBed.createComponent(SelectDictionaryDialogComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
