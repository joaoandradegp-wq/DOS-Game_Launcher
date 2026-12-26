unit Instalador;

{ Deteccao de jogo instalado + download/instalacao a partir do instalar.json (GitHub) }

interface

const
  URL_JSON = 'https://raw.githubusercontent.com/joaoandradegp-wq/DOS-Game_Launcher/refs/heads/main/instalar.json';

function  JogoInstalado(AId: Integer): Boolean;
function  Instalando: Boolean;
procedure CarregarVersoes;                    // consulta o JSON em segundo plano
procedure AtualizarBotaoJogo(AId: Integer);   // JOGAR / INSTALAR / ATUALIZAR
procedure IniciarInstalacao(AId: Integer);
procedure CancelarInstalacao(FecharDepois: Boolean);

implementation

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.Math, System.IOUtils,
  System.IniFiles, System.JSON, System.Zip, System.Net.HttpClient, Vcl.Forms,
  Unit1, Funcoes, Language, BotaoSteam;

const
  // Arquivos obrigatorios de cada jogo e expansoes, na ordem de Array_Games
  //   |  separa os arquivos (todos obrigatorios)
  //   ;  alternativas (basta um deles)
  //   *  curinga no nome (ex.: versao do SIGIL)
  //   \  no final = pasta
  Arquivos_Jogo: array[1..12] of string = (
    {01 BLOOD}       'commit.exe|cryptic.exe|BLOOD.cfg|GAME.DAT|BLOOD121.iso|Music\blood*.ogg',
    {02 CONSTRUCTOR} 'game.exe|CONSTRUCTR1.iso',
    {03 DOOM}        'doom.wad|SIGIL_v*.wad|SIGIL_SHREDS.wad|SIGIL_II_V*.wad|SIGIL_II_MP3_V*.wad',
    {04 DOOM II}     'doom2.wad',
    {05 DUKE3D}      'commit.exe|duke3d.exe|duke3d.cfg',
    {06 HERETIC}     'heretic.wad',
    {07 HEXEN}       'hexen.wad',
    {08 QUAKE}       'quakespasm.exe|qwcl.exe|qwsv.exe|qw_panel.exe|qw_skins.exe|qw\|' +
                     'id1\pak0.pak|id1\pak1.pak|hipnotic\pak0.pak|rogue\pak0.pak',
    {09 ROTT}        'setup.exe|rott.exe',
    {10 SW}          'commit.exe|sw.exe|sw.dat|SW.cfg|GAME.DAT|' +
                     'SWARRIOR.iso|MUSIC\Track*.ogg|' +
                     'Wanton.dat;wt.dat|dragon\sw.exe;sw_td.exe',
    {11 WAR2}        'war2.exe|DATA\MAINDAT.WAR|DATA\MUDDAT.CUD|DATA\REZDAT.WAR|' +
                     'DATA\SFXDAT.SUD|DATA\SNDDAT.WAR',
    {12 WOLF3D}      'Wolf3D.pk7|SoD.pk7|Wolf3D_Common.pk7|Wolf3D_Resources.pk3'
  );

type
  TDadosJogo = record
    Versao, Url, Backup: string;
  end;

  TThreadInstalar = class(TThread)
  private
    FId, FUltimoPct: Integer;
    FDados: TDadosJogo;
    FErro: string;
    procedure Progresso(IdTexto, Pct: Integer);
    procedure Recebendo(const Sender: TObject; AContentLength, AReadCount: Int64;
      var AAbort: Boolean);
    function  Baixar(const Url, Destino: string): Boolean;
    procedure Extrair(const Zip, Destino: string);
  protected
    procedure Execute; override;
  public
    constructor Create(AId: Integer);
  end;

var
  Versoes: array[1..12] of string; // versao publicada no JSON
  FInstalando, FCancelar, FFecharDepois: Boolean;

function PastaApp: string;
begin
  Result := ExtractFilePath(Application.ExeName);
end;

function PastaJogo(AId: Integer): string;
begin
  Result := PastaApp + Array_Games[AId][3];
end;

function Existe(const Caminho: string): Boolean;
var
  Busca: TSearchRec;
begin
  if Caminho.EndsWith('\') then
    Exit(DirectoryExists(Caminho));

  if not Caminho.Contains('*') then
    Exit(FileExists(Caminho));

  Result := System.SysUtils.FindFirst(Caminho, faAnyFile, Busca) = 0;
  if Result then
    System.SysUtils.FindClose(Busca);
end;

function ArquivosFaltando(AId: Integer): string;
var
  Item, Nome: string;
  Achou: Boolean;
begin
  Result := '';
  for Item in Arquivos_Jogo[AId].Split(['|']) do
  begin
    Achou := False;
    for Nome in Item.Split([';']) do
      if Existe(PastaJogo(AId) + Nome) then
        Achou := True;

    if not Achou then
      Result := Result + Item.Replace(';', ' / ') + sLineBreak;
  end;
end;

function JogoInstalado(AId: Integer): Boolean;
begin
  Result := (AId >= 1) and (AId <= 12) and (ArquivosFaltando(AId) = '');
end;

function Instalando: Boolean;
begin
  Result := FInstalando;
end;

function VersaoLocal(AId: Integer): string;
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(PastaApp + 'dos.ini');
  try
    // jogo copiado a mao conta como 1.0
    Result := Ini.ReadString('VERSAO', Array_Games[AId][1], '1.0');
  finally
    Ini.Free;
  end;
end;

procedure GravarVersao(AId: Integer; const Versao: string);
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(PastaApp + 'dos.ini');
  try
    Ini.WriteString('VERSAO', Array_Games[AId][1], Versao);
  finally
    Ini.Free;
  end;
end;

function VersaoMaior(const Nova, Atual: string): Boolean;
var
  N, A: TArray<string>;
  i, vn, va: Integer;
begin
  N := Nova.Split(['.']);
  A := Atual.Split(['.']);
  for i := 0 to Max(Length(N), Length(A)) - 1 do
  begin
    vn := 0;
    va := 0;
    if i < Length(N) then vn := StrToIntDef(N[i], 0);
    if i < Length(A) then va := StrToIntDef(A[i], 0);
    if vn <> va then
      Exit(vn > va);
  end;
  Result := False;
end;

// Le o JSON. Pode ser chamada fora da thread principal.
function LerCatalogo(var Dados: array of TDadosJogo): Boolean;
var
  Http: THTTPClient;
  Resp: IHTTPResponse;
  Raiz: TJSONValue;
  Lista: TJSONArray;
  Item: TJSONValue;
  i: Integer;
begin
  Result := False;
  Http := THTTPClient.Create;
  try
    Http.ConnectionTimeout := 10000;
    Http.ResponseTimeout := 15000;
    try
      Resp := Http.Get(URL_JSON);
      if Resp.StatusCode <> 200 then Exit;
      Raiz := TJSONObject.ParseJSONValue(Resp.ContentAsString(TEncoding.UTF8));
      try
        if (Raiz = nil) or not Raiz.TryGetValue<TJSONArray>('jogos', Lista) then Exit;
        for Item in Lista do
        begin
          i := StrToIntDef(Item.GetValue<string>('id', ''), 0);
          if (i >= 1) and (i <= Length(Dados)) then
          begin
            Dados[i - 1].Versao := Item.GetValue<string>('versao', '1.0');
            Dados[i - 1].Url    := Item.GetValue<string>('url', '');
            Dados[i - 1].Backup := Item.GetValue<string>('backup', '');
          end;
        end;
        Result := True;
      finally
        Raiz.Free;
      end;
    except
      Result := False;
    end;
  finally
    Http.Free;
  end;
end;

procedure AtualizarBotaoJogo(AId: Integer);
var
  Btn: TBotaoSteam;
begin
  if FInstalando or (AId < 1) or (AId > 12) then Exit;
  Btn := Form1_DGL.btn_start;

  {PHOBOS MODE - 01/02}
  // sem o Phobos Mode, jogo que nao existe deixa o botao apagado, sem INSTALAR
  if (not JogoInstalado(AId)) and (not Phobos_Ativo) then
  begin
    Btn.Estilo := esJogar;
    Btn.Caption := Lang_DGL(14);
    Btn.Enabled := False;
  end
  else if not JogoInstalado(AId) then
  begin
    Btn.Estilo := esInstalar;
    Btn.Caption := Lang_DGL(48);
    Btn.Enabled := True;
  end
  {PHOBOS MODE - 02/02}
  // ATUALIZAR tambem so aparece no Phobos Mode
  else if Phobos_Ativo and (Versoes[AId] <> '') and VersaoMaior(Versoes[AId], VersaoLocal(AId)) then
  begin
    Btn.Estilo := esAtualizar;
    Btn.Caption := Lang_DGL(49);
    Btn.Enabled := True;
  end
  else
  begin
    // no modo JOGAR nao mexe no Enabled (modo cliente controla isso)
    Btn.Estilo := esJogar;
    Btn.Caption := Lang_DGL(14);
  end;
end;

procedure CarregarVersoes;
begin
  TThread.CreateAnonymousThread(
    procedure
    var
      Dados: array[0..11] of TDadosJogo;
    begin
      if not LerCatalogo(Dados) then Exit;
      TThread.Synchronize(nil,
        procedure
        var
          i: Integer;
        begin
          for i := 1 to 12 do
            Versoes[i] := Dados[i - 1].Versao;
          if (id > 0) and Form1_DGL.Enabled then
            AtualizarBotaoJogo(id);
        end);
    end).Start;
end;

procedure TravarTela(Travar: Boolean);
begin
  Form1_DGL.lvJogos.Enabled := not Travar;
  Form1_DGL.Menu_Debug.Enabled := not Travar;
  Form1_DGL.Menu_Idioma.Enabled := not Travar;
end;

procedure IniciarInstalacao(AId: Integer);
begin
  if FInstalando then Exit;

  if JogoInstalado(AId) and
     (Application.MessageBox(PChar(Lang_DGL(57)), PChar(Application.Title),
        MB_ICONWARNING + MB_YESNO) <> IDYES) then
    Exit;

  FInstalando := True;
  FCancelar := False;
  FFecharDepois := False;
  TravarTela(True);
  Form1_DGL.btn_start.Progresso := 0;
  Form1_DGL.btn_start.Caption := Lang_DGL(50) + '...';
  TThreadInstalar.Create(AId);
end;

procedure CancelarInstalacao(FecharDepois: Boolean);
begin
  FCancelar := True;
  FFecharDepois := FecharDepois;
end;

{ TThreadInstalar }

constructor TThreadInstalar.Create(AId: Integer);
begin
  FId := AId;
  FUltimoPct := -1;
  FreeOnTerminate := True;
  inherited Create(False);
end;

procedure TThreadInstalar.Progresso(IdTexto, Pct: Integer);
begin
  if Pct = FUltimoPct then Exit;
  FUltimoPct := Pct;
  Synchronize(
    procedure
    begin
      Form1_DGL.btn_start.Progresso := Pct;
      Form1_DGL.btn_start.Caption := Format('%s... %d%%', [Lang_DGL(IdTexto), Pct]);
      Form1_DGL.btn_start.Update; // desenha na hora
    end);
end;

procedure TThreadInstalar.Recebendo(const Sender: TObject; AContentLength,
  AReadCount: Int64; var AAbort: Boolean);
begin
  AAbort := FCancelar;
  if AContentLength > 0 then
    Progresso(50, AReadCount * 100 div AContentLength);
end;

// converte o link de compartilhamento do Google Drive em download direto
function LinkDireto(const Url: string): string;
var
  p: Integer;
  IdArq: string;
begin
  Result := Url;
  if not Url.Contains('drive.google.com') then Exit;

  p := Pos('/file/d/', Url);
  if p > 0 then
    IdArq := Copy(Url, p + 8, MaxInt)
  else
  begin
    p := Pos('id=', Url);
    if p = 0 then Exit;
    IdArq := Copy(Url, p + 3, MaxInt);
  end;
  IdArq := IdArq.Split(['/', '?', '&'])[0];

  Result := 'https://drive.usercontent.google.com/download?id=' + IdArq +
            '&export=download&confirm=t';
end;

// todo ZIP comeca com "PK"; uma pagina HTML nao
function EhZip(Arq: TStream): Boolean;
var
  Assinatura: array[0..1] of Byte;
begin
  Arq.Position := 0;
  Result := (Arq.Read(Assinatura, 2) = 2) and
            (Assinatura[0] = $50) and (Assinatura[1] = $4B);
end;

function TThreadInstalar.Baixar(const Url, Destino: string): Boolean;
var
  Http: THTTPClient;
  Arq: TFileStream;
begin
  Result := False;
  if (Url = '') or FCancelar then Exit;
  FUltimoPct := -1;
  try
    Http := THTTPClient.Create;
    try
      Http.ConnectionTimeout := 15000;
      Http.OnReceiveData := Recebendo;
      Arq := TFileStream.Create(Destino, fmCreate);
      try
        Result := (Http.Get(LinkDireto(Url), Arq).StatusCode = 200) and not FCancelar
                  and EhZip(Arq); // senao, tenta o backup
      finally
        Arq.Free;
      end;
    finally
      Http.Free;
    end;
  except
    Result := False;
  end;
end;

procedure TThreadInstalar.Extrair(const Zip, Destino: string);
var
  Z: TZipFile;
  Entrada: TStream;
  Saida: TFileStream;
  Cabecalho: TZipHeader;
  Buf: TBytes;
  Total, Feito, Resta: Int64;
  i, n: Integer;
  Nome, Alvo: string;
begin
  SetLength(Buf, 1024 * 1024);
  Z := TZipFile.Create;
  try
    Z.Open(Zip, zmRead);
    Total := 0;
    Feito := 0;
    FUltimoPct := -1;
    for i := 0 to Z.FileCount - 1 do
      Inc(Total, Z.FileInfo[i].UncompressedSize);

    for i := 0 to Z.FileCount - 1 do
    begin
      if FCancelar then Abort;
      Nome := Z.FileName[i].Replace('/', '\');
      if Nome.Contains('..') then Continue;
      Alvo := Destino + Nome;

      if Nome.EndsWith('\') then
      begin
        ForceDirectories(Alvo);
        Continue;
      end;

      ForceDirectories(ExtractFilePath(Alvo));
      Resta := Z.FileInfo[i].UncompressedSize;
      Z.Read(i, Entrada, Cabecalho);
      try
        Saida := TFileStream.Create(Alvo, fmCreate);
        try
          while Resta > 0 do
          begin
            if FCancelar then Abort;
            n := Entrada.Read(Buf[0], Integer(Min(Resta, Int64(Length(Buf)))));
            if n <= 0 then
              raise Exception.Create('ZIP: ' + Nome);
            Saida.WriteBuffer(Buf[0], n);
            Dec(Resta, n);
            Inc(Feito, n);
            if Total > 0 then
              Progresso(51, Feito * 100 div Total);
          end;
        finally
          Saida.Free;
        end;
      finally
        Entrada.Free;
      end;
    end;
  finally
    Z.Free;
  end;
end;

procedure TThreadInstalar.Execute;
var
  Dados: array[0..11] of TDadosJogo;
  PastaTemp, Zip, Faltam: string;
begin
  PastaTemp := PastaApp + 'TEMP\';
  Zip := PastaTemp + 'jogo_' + Array_Games[FId][1] + '.zip';
  try
    try
      if not LerCatalogo(Dados) then
        raise Exception.Create(Lang_DGL(52));
      FDados := Dados[FId - 1];
      if (FDados.Url = '') and (FDados.Backup = '') then
        raise Exception.Create(Lang_DGL(53));

      ForceDirectories(PastaTemp);
      if not Baixar(FDados.Url, Zip) and not Baixar(FDados.Backup, Zip) then
      begin
        if FCancelar then Abort;
        raise Exception.Create(Lang_DGL(54));
      end;

      // troca o texto antes de qualquer demora (antivirus, apagar, abrir o ZIP)
      FUltimoPct := -1;
      Progresso(51, 0);

      // so apaga a versao antiga depois que o download deu certo
      if (VersaoMaior(FDados.Versao, VersaoLocal(FId))) and JogoInstalado(FId) then
        TDirectory.Delete(PastaJogo(FId), True);

      Extrair(Zip, PastaJogo(FId));

      Faltam := ArquivosFaltando(FId);
      if Faltam <> '' then
        raise Exception.Create(Lang_DGL(56) + sLineBreak + sLineBreak + Faltam);

      GravarVersao(FId, FDados.Versao);
    except
      on EAbort do ; // cancelado pelo usuario
      on E: Exception do FErro := E.Message;
    end;
  finally
    System.SysUtils.DeleteFile(Zip);

    Synchronize(
      procedure
      begin
        FInstalando := False;
        if FDados.Versao <> '' then
          Versoes[FId] := FDados.Versao;
        Form1_DGL.btn_start.Progresso := -1;
        TravarTela(False);

        if FFecharDepois then
        begin
          Form1_DGL.Close;
          Exit;
        end;

        if FErro <> '' then
          Application.MessageBox(PChar(Lang_DGL(55) + sLineBreak + FErro),
            PChar(Application.Title), MB_ICONERROR);

        Funcao_Config_Opcoes; // redesenha as opcoes e o botao
        Form1_DGL.lvJogos.Invalidate; // atualiza o cinza da lista
      end);
  end;
end;

end.
