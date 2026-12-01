unit UCloakingDevicePlaceholders;

{$mode ObjFPC}{$H+}

interface

uses
  Classes,
  SysUtils,
  UPlaceholderReplacerCommons;

function GetCloakingDevicePlaceholderReplacers: TPlaceholderReplacerArray;

implementation

function GetCloakingDevicePlaceholderReplacers: TPlaceholderReplacerArray;
begin
  Result := nil;
  SetLength(Result, 4);

  Result[0] := GetHitpointsReplacer;   
  Result[1] := GetExplosionHitpointsReplacer;
  Result[2] := GetMassReplacer;
  Result[3] := GetVolumeReplacer;
end;

end.
