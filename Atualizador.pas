unit Atualizador;

{ Verificacao de atualizacao do DOS Game Launcher.

  Le o update.json do GitHub, compara com a versao atual (passada pelo .dpr)
  e, se houver versao nova, pergunta ao usuario. OK = baixa o instalador (com
  barra de progresso), abre o instalador e fecha o launcher. Cancelar = fecha
  o launcher.

  Todos os textos vem do Language.pas (Lang_DGL ids 39 a 47), entao seguem o
  idioma escolhido no DGL (Automatico / Portugues / English).

  Formato do update.json:
    (version: "3.1", url: link do DGL_Setup.exe) }

interface

const
  URL_UPDATE =
    'https://raw.githubusercontent.com/joaoandradegp-wq/DOS-Game_Launcher/main/update.json';

  { False = se nao conseguir consultar o JSON (sem internet), o programa abre
    normalmente. True = sem conseguir verificar, o programa nao abre. }
  BLOQUEAR_SEM_VERIFICAR = False;

{ AVersaoAtual: versao deste executavel (DGL_VERSAO do .dpr).
  Retorna True se o programa pode continuar abrindo.
  Retorna False se deve fechar (usuario cancelou, download falhou ou o
  instalador foi aberto).
  Precisa ser chamada depois de Lang_Load, para usar o idioma certo. }
function VerificarAtualizacao(const AVersaoAtual: string): Boolean;

implementation

uses
  System.SysUtils, System.Classes, System.JSON, System.IOUtils,
  System.Net.HttpClient, System.Net.URLClient,
  Winapi.Windows, Winapi.ShellAPI,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.ComCtrls,
  Language;

const
  TITULO_MSG = 'DOS Game Launcher';

type
  { Janela de download montada so por codigo (nao tem .dfm), no mesmo
    estilo da splash. }
  TFormAtualizacao = class(TForm)
  private
    FTitulo: TLabel;
    FStatus: TLabel;
    FBarra: TProgressBar;
    procedure ReceberDados(const Sender: TObject; AContentLength,
      AReadCount: Int64; var AAbort: Boolean);
  public
    constructor Create(AOwner: TComponent); override;
    function Baixar(const AUrl, ADestino: string): Boolean;
  end;

{ TFormAtualizacao }

constructor TFormAtualizacao.Create(AOwner: TComponent);
var
  Esc: Integer;

  function S(V: Integer): Integer;
  begin
    Result := MulDiv(V, Esc, 96);
  end;

begin
  inherited CreateNew(AOwner);   // form so por codigo, sem .dfm
  Esc := Screen.PixelsPerInch;

  BorderStyle := bsNone;
  Position := poScreenCenter;
  FormStyle := fsStayOnTop;
  Color := TColor(RGB(24, 26, 32));
  ClientWidth := S(600);
  ClientHeight := S(200);

  FTitulo := TLabel.Create(Self);
  FTitulo.Parent := Self;
  FTitulo.Caption := Lang_DGL(39);   // ATUALIZANDO / UPDATING
  FTitulo.Font.Name := 'Segoe UI';
  FTitulo.Font.Height := -S(36);
  FTitulo.Font.Style := [fsBold];
  FTitulo.Font.Color := clWhite;
  FTitulo.AutoSize := False;
  FTitulo.Alignment := taCenter;
  FTitulo.SetBounds(0, S(50), ClientWidth, S(52));

  FStatus := TLabel.Create(Self);
  FStatus.Parent := Self;
  FStatus.Caption := Lang_DGL(40);   // Conectando... / Connecting...
  FStatus.Font.Name := 'Segoe UI';
  FStatus.Font.Height := -S(14);
  FStatus.Font.Color := TColor(RGB(150, 158, 168));
  FStatus.AutoSize := False;
  FStatus.Alignment := taCenter;
  FStatus.SetBounds(0, S(112), ClientWidth, S(24));

  FBarra := TProgressBar.Create(Self);
  FBarra.Parent := Self;
  FBarra.SetBounds(S(40), S(156), ClientWidth - S(80), S(10));
  FBarra.Min := 0;
  FBarra.Max := 100;
end;

procedure TFormAtualizacao.ReceberDados(const Sender: TObject; AContentLength,
  AReadCount: Int64; var AAbort: Boolean);
begin
  if AContentLength > 0 then
  begin
    FBarra.Position := Integer(AReadCount * 100 div AContentLength);
    FStatus.Caption := Format(Lang_DGL(41),
      [FBarra.Position, AReadCount / 1048576, AContentLength / 1048576]);
  end
  else
    FStatus.Caption := Format(Lang_DGL(42), [AReadCount / 1048576]);

  Application.ProcessMessages;   // repinta a janela enquanto o download roda
end;

function TFormAtualizacao.Baixar(const AUrl, ADestino: string): Boolean;
var
  Cli: THTTPClient;
  Arq: TFileStream;
  Resp: IHTTPResponse;
begin
  Result := False;
  Cli := THTTPClient.Create;
  try
    Cli.ConnectionTimeout := 10000;
    Cli.ResponseTimeout := 30000;
    Cli.OnReceiveData := ReceberDados;
    Arq := TFileStream.Create(ADestino, fmCreate);
    try
      try
        Resp := Cli.Get(AUrl, Arq);   // segue o redirect do GitHub Releases
        Result := (Resp.StatusCode = 200) and (Arq.Size > 0);
      except
        Result := False;
      end;
    finally
      Arq.Free;
    end;
  finally
    Cli.Free;
  end;

  if not Result then
    DeleteFile(PChar(ADestino));
end;

{ Funcoes auxiliares }

{ Compara versoes "2.4", "1.10.3" etc. numero a numero.
  Retorna -1 se A < B, 0 se iguais, 1 se A > B. }
function CompararVersoes(const A, B: string): Integer;
var
  PA, PB: TArray<string>;
  I, VA, VB, Qtd: Integer;
begin
  PA := A.Split(['.']);
  PB := B.Split(['.']);
  Qtd := Length(PA);
  if Length(PB) > Qtd then
    Qtd := Length(PB);

  for I := 0 to Qtd - 1 do
  begin
    VA := 0;
    VB := 0;
    if I < Length(PA) then VA := StrToIntDef(Trim(PA[I]), 0);
    if I < Length(PB) then VB := StrToIntDef(Trim(PB[I]), 0);
    if VA < VB then Exit(-1);
    if VA > VB then Exit(1);
  end;
  Result := 0;
end;

{ Le o update.json do GitHub. Retorna False se nao conseguir. }
function ObterInfoUpdate(out Versao, Url: string): Boolean;
var
  Cli: THTTPClient;
  Resp: IHTTPResponse;
  Json: TJSONValue;
begin
  Result := False;
  Versao := '';
  Url := '';
  Cli := THTTPClient.Create;
  try
    Cli.ConnectionTimeout := 5000;
    Cli.ResponseTimeout := 8000;
    try
      // o parametro t evita que o cache do GitHub devolva um JSON antigo
      Resp := Cli.Get(URL_UPDATE + '?t=' + IntToStr(GetTickCount64));
      if Resp.StatusCode <> 200 then
        Exit;

      Json := TJSONObject.ParseJSONValue(Resp.ContentAsString(TEncoding.UTF8));
      if Json = nil then
        Exit;
      try
        Result := Json.TryGetValue<string>('version', Versao) and
                  Json.TryGetValue<string>('url', Url) and
                  (Versao <> '') and (Url <> '');
      finally
        Json.Free;
      end;
    except
      Result := False;
    end;
  finally
    Cli.Free;
  end;
end;

function VerificarAtualizacao(const AVersaoAtual: string): Boolean;
var
  VersaoNova, UrlInstalador, NomeArq, Destino: string;
  Frm: TFormAtualizacao;
  Baixou: Boolean;
begin
  Result := True;

  if not ObterInfoUpdate(VersaoNova, UrlInstalador) then
  begin
    if BLOQUEAR_SEM_VERIFICAR then
    begin
      MessageBox(0, PChar(Lang_DGL(43)), TITULO_MSG, MB_ICONERROR or MB_OK);
      Result := False;
    end;
    Exit;
  end;

  // ja esta na versao atual (ou mais nova): segue a abertura normal
  if CompararVersoes(VersaoNova, AVersaoAtual) <= 0 then
    Exit;

  if MessageBox(0, PChar(Format(Lang_DGL(44), [AVersaoAtual, VersaoNova])),
       PChar(TITULO_MSG + ' - ' + Lang_DGL(45)),
       MB_OKCANCEL or MB_ICONINFORMATION or MB_TOPMOST) <> IDOK then
    Exit(False);

  // pasta temporaria do usuario + nome do .exe que esta na URL
  NomeArq := TPath.GetFileName(StringReplace(UrlInstalador, '/', '\', [rfReplaceAll]));
  if NomeArq = '' then
    NomeArq := 'DGL_Setup.exe';
  Destino := TPath.Combine(TPath.GetTempPath, NomeArq);

  Frm := TFormAtualizacao.Create(nil);
  try
    Frm.Show;
    Frm.Update;
    Baixou := Frm.Baixar(UrlInstalador, Destino);
  finally
    Frm.Free;
  end;

  if not Baixou then
  begin
    MessageBox(0, PChar(Lang_DGL(46)), TITULO_MSG, MB_ICONERROR or MB_OK);
    Exit(False);
  end;

  // abre o instalador; o launcher se fecha logo em seguida (Result = False)
  if ShellExecute(0, 'open', PChar(Destino), nil, nil, SW_SHOWNORMAL) <= 32 then
    MessageBox(0, PChar(Lang_DGL(47) + sLineBreak + Destino),
      TITULO_MSG, MB_ICONERROR or MB_OK);

  Result := False;
end;

end.
