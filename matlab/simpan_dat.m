function simpan_dat(nama, M, header)
% SIMPAN_DAT  Tulis matriks M ke berkas teks berkolom (dibaca GNUplot).
fid = fopen(nama, 'w');
fprintf(fid, '# %s\n', header);
fprintf(fid, [repmat('%.6g ', 1, size(M,2)) '\n'], M');
fclose(fid);
end
