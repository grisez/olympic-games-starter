import { TestBed } from '@angular/core/testing';

import { OlympicService } from './olympic.service';
import { provideHttpClient, withInterceptorsFromDi } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';

describe('OlympicService', () => {
  let service: OlympicService;
  let http: HttpTestingController;

  beforeEach(() => {
    TestBed.configureTestingModule({
    imports: [],
    providers: [provideHttpClient(withInterceptorsFromDi()), provideHttpClientTesting()]
});
    service = TestBed.inject(OlympicService);
    http = TestBed.inject(HttpTestingController);
  });

  afterEach(() => http.verify());

  it('should be created', () => {
    expect(service).toBeTruthy();
  });

  it('should return an empty list without sending the request again when loading fails', () => {
    spyOn(console, 'error');
    let result: unknown;

    service.getOlympics().subscribe((olympics) => (result = olympics));
    http.expectOne('./assets/mock/olympic.json').flush('', { status: 500, statusText: 'Server Error' });

    expect(result).toEqual([]);
  });
});
