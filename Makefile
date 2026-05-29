.PHONY: ditto olam alar download-alar download-olam db-alar db-olam db-sample run-web clean-web

ditto:
	flutter pub run rename --appname "ditto" --bundleId "com.ajinasokan.ditto"
	dart run scripts/bootstrap.dart ditto_icon
	
olam:
	flutter pub run rename --appname "Olam" --bundleId "com.olam" --launcherIcon olam_icon
	dart run scripts/bootstrap.dart olam_icon

alar:
	flutter pub run rename --appname "Alar" --bundleId "ink.alar" --launcherIcon alar_icon
	dart run scripts/bootstrap.dart alar_icon

download-alar:
	dart run scripts/downloader.dart alar

download-olam:
	dart run scripts/downloader.dart olam datuk

db-alar:
	dart run scripts/builder.dart alar

db-olam:
	dart run scripts/builder.dart olam

db-sample:
	dart run scripts/builder.dart sample

run-web:
	flutter run -d web-server --web-port 8081 --web-hostname 0.0.0.0

clean-web:
	flutter clean
	flutter pub get
	flutter run -d web-server --web-port 8081 --web-hostname 0.0.0.0