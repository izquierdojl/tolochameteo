Name:           tolochameteo
Version:        @VERSION@
Release:        1%{?dist}
Summary:        Previsión y datos meteorológicos de AEMET
License:        MIT
URL:            https://github.com/izquierdojl/tolochameteo
BuildArch:      x86_64
Requires:       gtk3
Requires:       libblkid
Requires:       xz-libs
Requires:       geoclue2

%description
Aplicación de escritorio para consultar la previsión municipal,
los datos de estaciones y los mapas de radar de AEMET.

%install
rm -rf %{buildroot}
mkdir -p %{buildroot}/opt/tolochameteo
cp -r %{_sourcedir}/build/linux/x64/release/bundle/. %{buildroot}/opt/tolochameteo/
mkdir -p %{buildroot}/usr/bin
ln -s /opt/tolochameteo/tolochameteo %{buildroot}/usr/bin/tolochameteo
install -Dm644 %{_sourcedir}/packaging/linux/com.izquierdojl.tolochameteo.desktop %{buildroot}/usr/share/applications/com.izquierdojl.tolochameteo.desktop
install -Dm644 %{_sourcedir}/packaging/linux/iconos/16x16/apps/com.izquierdojl.tolochameteo.png %{buildroot}/usr/share/icons/hicolor/16x16/apps/com.izquierdojl.tolochameteo.png
install -Dm644 %{_sourcedir}/packaging/linux/iconos/32x32/apps/com.izquierdojl.tolochameteo.png %{buildroot}/usr/share/icons/hicolor/32x32/apps/com.izquierdojl.tolochameteo.png
install -Dm644 %{_sourcedir}/packaging/linux/iconos/48x48/apps/com.izquierdojl.tolochameteo.png %{buildroot}/usr/share/icons/hicolor/48x48/apps/com.izquierdojl.tolochameteo.png
install -Dm644 %{_sourcedir}/packaging/linux/iconos/64x64/apps/com.izquierdojl.tolochameteo.png %{buildroot}/usr/share/icons/hicolor/64x64/apps/com.izquierdojl.tolochameteo.png
install -Dm644 %{_sourcedir}/packaging/linux/iconos/128x128/apps/com.izquierdojl.tolochameteo.png %{buildroot}/usr/share/icons/hicolor/128x128/apps/com.izquierdojl.tolochameteo.png
install -Dm644 %{_sourcedir}/packaging/linux/iconos/256x256/apps/com.izquierdojl.tolochameteo.png %{buildroot}/usr/share/icons/hicolor/256x256/apps/com.izquierdojl.tolochameteo.png
install -Dm644 %{_sourcedir}/packaging/linux/iconos/512x512/apps/com.izquierdojl.tolochameteo.png %{buildroot}/usr/share/icons/hicolor/512x512/apps/com.izquierdojl.tolochameteo.png
install -Dm644 %{_sourcedir}/packaging/linux/iconos/scalable/apps/com.izquierdojl.tolochameteo.svg %{buildroot}/usr/share/icons/hicolor/scalable/apps/com.izquierdojl.tolochameteo.svg

%files
%defattr(-,root,root,-)
/opt/tolochameteo
/usr/bin/tolochameteo
/usr/share/applications/com.izquierdojl.tolochameteo.desktop
/usr/share/icons/hicolor/16x16/apps/com.izquierdojl.tolochameteo.png
/usr/share/icons/hicolor/32x32/apps/com.izquierdojl.tolochameteo.png
/usr/share/icons/hicolor/48x48/apps/com.izquierdojl.tolochameteo.png
/usr/share/icons/hicolor/64x64/apps/com.izquierdojl.tolochameteo.png
/usr/share/icons/hicolor/128x128/apps/com.izquierdojl.tolochameteo.png
/usr/share/icons/hicolor/256x256/apps/com.izquierdojl.tolochameteo.png
/usr/share/icons/hicolor/512x512/apps/com.izquierdojl.tolochameteo.png
/usr/share/icons/hicolor/scalable/apps/com.izquierdojl.tolochameteo.svg

%changelog
* Sun Nov 22 2026 izquierdojl <jlizquierdo@jlizquierdo.com> - @VERSION@-1
- Paquete inicial de TolochaMeteo.
