unit Service.API;

interface

uses
  System.SysUtils, System.Classes, System.JSON, System.Net.HttpClient, System.Net.URLClient, System.Net.HttpClientComponent,
  System.Generics.Collections, Model.Paises;

type
  TApiService = class
  private
    FHttp: TNetHTTPClient;
  public
    constructor Create;
    destructor Destroy; override;
    function ObterDadoPais(const APais: string): TObjectList<TPaisesModel>;
  end;

implementation

{ TApiService }

constructor TApiService.Create;
begin
  FHttp := TNetHTTPClient.Create(nil);
end;

destructor TApiService.Destroy;
begin
  FHttp.Free;
  inherited;
end;

function TApiService.ObterDadoPais(const APais: string): TObjectList<TPaisesModel>;
var
  Response: IHTTPResponse;
  JsonArray: TJSONArray;
  JsonValue: TJSONValue;
  JsonItem: TJSONObject;
  Pais: TPaisesModel;
  CapitalArray: TJSONArray;
  NameObj: TJSONObject;
  CurrenciesObj: TJSONObject;
  CurrencyKey: string;
begin
  if APais.Trim = '' then
    raise Exception.Create('Informe o nome do país.');

  Result := TObjectList<TPaisesModel>.Create(True);

  try
    Response := FHttp.Get(
      'https://restcountries.com/v3.1/name/' + APais
    );

    if Response.StatusCode <> 200 then
      raise Exception.Create('País não encontrado.');

    JsonArray :=
      TJSONObject.ParseJSONValue(Response.ContentAsString) as TJSONArray;

    try
      for JsonValue in JsonArray do
      begin
        if not (JsonValue is TJSONObject) then
          Continue;

        JsonItem := JsonValue as TJSONObject;
        Pais := TPaisesModel.Create;

        if JsonItem.TryGetValue<TJSONObject>('name', NameObj) then
          Pais.Name := NameObj.GetValue<string>('official');


        if JsonItem.TryGetValue<TJSONArray>('capital', CapitalArray) then
          if CapitalArray.Count > 0 then
            Pais.Capital := CapitalArray.Items[0].Value;

        Pais.Region := JsonItem.GetValue<string>('region');

        Pais.Population := JsonItem.GetValue<Int64>('population');

        if JsonItem.TryGetValue<TJSONObject>('currencies', CurrenciesObj) then
        begin
          if CurrenciesObj.Count > 0 then
          begin
            CurrencyKey := CurrenciesObj.Pairs[0].JsonString.Value;
            Pais.Currency :=
              (CurrenciesObj.GetValue(CurrencyKey) as TJSONObject)
                .GetValue<string>('name');
          end;
        end;

        Result.Add(Pais);
      end;
    finally
      JsonArray.Free;
    end;

  except
    on E: Exception do
    begin
      Result.Free;
      raise Exception.Create('Erro ao consultar país: ' + E.Message);
    end;
  end;
end;

end.

