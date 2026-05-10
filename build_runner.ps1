cd c:\FlutterProjects\lista_de_compras
dart run build_runner build --delete-conflicting-outputs 2>&1 | Tee-Object -FilePath "build_output.txt"
