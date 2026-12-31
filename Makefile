.PHONY: bootstrap gen format analyze test run-aurora run-ember run-ui-kit-demo run-auth-demo build-web check-bundles
bootstrap:
	flutter pub get

gen:
	cd packages/brands/brand_aurora && dart run build_runner build
	cd packages/brands/brand_ember && dart run build_runner build

format:
	dart format apps/*/lib apps/*/test packages/ui_kit/test packages/*/lib packages/features/*/lib packages/brands/*/lib

analyze:
	flutter analyze

test:
	cd packages/ui_kit && flutter test
	cd apps/aurora_app && flutter test
	cd apps/ember_app && flutter test
	cd apps/ui_kit_demo && flutter test
	cd apps/auth_demo && flutter test

run-aurora:
	cd apps/aurora_app && flutter run -d chrome

run-ember:
	cd apps/ember_app && flutter run -d chrome

run-ui-kit-demo:
	cd apps/ui_kit_demo && flutter run -d chrome

run-auth-demo:
	cd apps/auth_demo && flutter run -d chrome

build-web:
	cd apps/aurora_app && flutter build web --release --no-web-resources-cdn
	cd apps/ember_app && flutter build web --release --no-web-resources-cdn
	cd apps/ui_kit_demo && flutter build web --release --no-web-resources-cdn
	cd apps/auth_demo && flutter build web --release --no-web-resources-cdn

check-bundles:
	python3 scripts/check_bundles.py
