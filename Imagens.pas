unit Imagens;

{ Carrega TODAS as imagens externas na abertura e as mantem em memoria.
    CONFIG\png\       -> capas do img_game   (nome do arquivo sem extensao = nome da imagem)
    CONFIG\png\BACK\  -> fundos do img_fundo
  As imagens sao localizadas SEMPRE pelo nome (ex.: '08S', '03-04'), sem diferenciar
  maiusculas de minusculas. Os objetos pertencem a este cache: nao liberar. }

interface

uses
  System.SysUtils, System.Classes, System.IOUtils,
  System.Generics.Collections, Vcl.Graphics, Vcl.Forms;

var
  {IMAGENS EXTERNAS - 01/07}
  GProgressoImagens: TProc<Integer, Integer> = nil;   // (atual, total), usado pela splash

procedure CarregarImagens;
function ObterCapa(const Nome: string): TWICImage;    // nil se nao existir
function ObterFundo(const Nome: string): TWICImage;   // nil se nao existir

implementation

var
  Capas, Fundos: TObjectDictionary<string, TWICImage>;

{IMAGENS EXTERNAS - 02/07}
function PastaPNG: string;
begin
Result:=IncludeTrailingPathDelimiter(ExtractFilePath(Application.ExeName))+'CONFIG\png\';
end;
//----------------------------------------------------------------------
procedure CarregarImagens;
var
ListaCapas, ListaFundos: TArray<string>;
Total, Atual: Integer;

  procedure Carregar(const Lista: TArray<string>; Dest: TObjectDictionary<string, TWICImage>);
  var
  Arq, Nome: string;
  Wic: TWICImage;
  begin
    for Arq in Lista do
    begin
    Inc(Atual);

      if Assigned(GProgressoImagens) then
      GProgressoImagens(Atual, Total);

    Nome:=LowerCase(ChangeFileExt(ExtractFileName(Arq), ''));

      if Dest.ContainsKey(Nome) then
      Continue;

    Wic:=TWICImage.Create;
      try
      Wic.LoadFromFile(Arq);
      Wic.InterpolationMode:=wipmHighQualityCubic;
      Dest.Add(Nome, Wic);
      except
      Wic.Free; // arquivo invalido: descarta
      end;
    end;
  end;

begin
Capas.Clear;
Fundos.Clear;

ListaCapas :=nil;
ListaFundos:=nil;

  if DirectoryExists(PastaPNG) then
  ListaCapas:=TDirectory.GetFiles(PastaPNG, '*.png');

  if DirectoryExists(PastaPNG + 'BACK\') then
  ListaFundos:=TDirectory.GetFiles(PastaPNG + 'BACK\', '*.png');

Total:=Length(ListaCapas) + Length(ListaFundos);
Atual:=0;

Carregar(ListaCapas, Capas);
Carregar(ListaFundos, Fundos);
end;
//----------------------------------------------------------------------
function ObterCapa(const Nome: string): TWICImage;
begin
  if not Capas.TryGetValue(LowerCase(Nome), Result) then
  Result:=nil;
end;
//----------------------------------------------------------------------
function ObterFundo(const Nome: string): TWICImage;
begin
  if not Fundos.TryGetValue(LowerCase(Nome), Result) then
  Result:=nil;
end;

initialization
Capas :=TObjectDictionary<string, TWICImage>.Create([doOwnsValues]);
Fundos:=TObjectDictionary<string, TWICImage>.Create([doOwnsValues]);

finalization
Capas.Free;
Fundos.Free;

end.
