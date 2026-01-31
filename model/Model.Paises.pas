unit Model.Paises;

interface

type
  TPaisesModel = class
  private
    FName: string;
    FCapital: string;
    FRegion: string;
    FPopulation: Int64;
    FCurrency: string;
  public
    property Name: string read FName write FName;
    property Capital: string read FCapital write FCapital;
    property Region: string read FRegion write FRegion;
    property Population: Int64 read FPopulation write FPopulation;
    property Currency: string read FCurrency write FCurrency;
  end;

implementation

end.
