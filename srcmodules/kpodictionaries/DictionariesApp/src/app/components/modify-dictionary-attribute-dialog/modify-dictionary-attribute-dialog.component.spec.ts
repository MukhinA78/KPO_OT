import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ModifyDictionaryAttributeDialog } from './modify-dictionary-attribute-dialog.component';

describe('ModifyDictionaryRecordComponent', () => {
  let component: ModifyDictionaryAttributeDialog;
  let fixture: ComponentFixture<ModifyDictionaryAttributeDialog>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [ModifyDictionaryAttributeDialog]
    })
    .compileComponents();

    fixture = TestBed.createComponent(ModifyDictionaryAttributeDialog);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
