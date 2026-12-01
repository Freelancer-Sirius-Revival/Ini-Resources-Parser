unit URepairPlaceholders;

{$mode ObjFPC}{$H+}

interface

uses
  Classes,
  SysUtils,
  UPlaceholderReplacerCommons;

function GetRepairPlaceholderReplacers: TPlaceholderReplacerArray;

implementation

function GetRepairPlaceholderReplacers: TPlaceholderReplacerArray;
begin
  Result := nil;
  SetLength(Result, 4);

  Result[0] := GetHitpointsReplacer;     
  Result[1] := GetExplosionHitpointsReplacer;
  Result[2] := GetMassReplacer;
  Result[3] := GetVolumeReplacer;
end;

end.
