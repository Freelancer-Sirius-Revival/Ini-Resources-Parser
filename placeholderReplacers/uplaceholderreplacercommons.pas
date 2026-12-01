unit UPlaceholderReplacerCommons;

{$mode ObjFPC}{$H+}

interface

uses
  Classes,
  SysUtils;

type
  TReplacer = function(const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;

  TPlaceholderReplacer = record
    Placeholder: String;
    Replacer: TReplacer;
  end;
  TPlaceholderReplacerArray = array of TPlaceholderReplacer;

function ParseFloatStringToNumberString(const Val: String): String;
function GetMassReplacer: TPlaceholderReplacer;
function GetVolumeReplacer: TPlaceholderReplacer;
function GetHitpointsReplacer: TPlaceholderReplacer;
function GetExplosionHitpointsReplacer: TPlaceholderReplacer;
function GetPowerUsageReplacer: TPlaceholderReplacer;

implementation

uses
  Math,
  UBlockParsing;

function ParseFloatStringToNumberString(const Val: String): String;
var
  Parsed: Single;
begin
  Result := Val;
  if TryStrToFloat(Result, Parsed) then
    Result := Parsed.ToString(TFloatFormat.ffNumber, 0, 2).TrimRight('0').TrimRight('.');
end;

function MassReplacer(const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
begin
  Result := ParseFloatStringToNumberString(FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'mass'));
end;

function GetMassReplacer: TPlaceholderReplacer;
begin
  Result.Placeholder := '$mass';
  Result.Replacer := @MassReplacer;
end;

function VolumeReplacer(const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
begin
  Result := ParseFloatStringToNumberString(FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'volume'));
end;

function GetVolumeReplacer: TPlaceholderReplacer;
begin
  Result.Placeholder := '$volume';
  Result.Replacer := @VolumeReplacer;
end;

function HitpointsReplacer(const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
begin
  Result := ParseFloatStringToNumberString(FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'hit_pts'));
end;

function GetHitpointsReplacer: TPlaceholderReplacer;
begin
  Result.Placeholder := '$hitpoints';
  Result.Replacer := @HitpointsReplacer;
end;

function ExplosionHitpointsReplacer(const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
var
  HitPts: Single;
  ExplResistance: Single;
begin
  Result := FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'hit_pts');
  if TryStrToFloat(Result, HitPts) and TryStrToFloat(FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'explosion_resistance'), ExplResistance) then
  begin
    if ExplResistance <> 0 then
    begin
      // Ceil to make sure we never get a zero value, as this would be misleading to the player.
      Result := Single(Ceil(HitPts / ExplResistance)).ToString(TFloatFormat.ffNumber, 0, 0);
    end
    else
      Result := 'Immune';
  end;
end;

function GetExplosionHitpointsReplacer: TPlaceholderReplacer;
begin
  Result.Placeholder := '$explosionHitpoints';
  Result.Replacer := @ExplosionHitpointsReplacer;
end;

function PowerUsageReplacer(const FileStrings: TStrings; const BlockBeginLineNumber: ValSInt; const BlockEndLineNumber: ValSInt): String;
begin
  Result := ParseFloatStringToNumberString(FindKeyValue(FileStrings, BlockBeginLineNumber, BlockEndLineNumber, 'power_usage'));
end;

function GetPowerUsageReplacer: TPlaceholderReplacer;
begin
  Result.Placeholder := '$powerUsage';
  Result.Replacer := @PowerUsageReplacer;
end;

end.
