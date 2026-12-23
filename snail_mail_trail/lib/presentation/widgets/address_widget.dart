import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_extra_fields/form_builder_extra_fields.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/managers/contact_page_manager.dart';
import 'package:watch_it/watch_it.dart';
import 'package:world_picker/model/country_model.dart';
import 'package:world_picker/services/world_picker_service.dart';

enum PopUpItem {
  addSubAdministrativeArea,
  addSubLocality,
  addPoBox,
  addNeighborhood,
}

class AddressWidget extends WatchingWidget {
  AddressWidget({
    super.key,
    required this._address,
    required this._namePrefix, // because each field has to be unique, otherwise gets overwritten in the form!!
  });

  final Address _address;
  final String _namePrefix;
  final postalCodeFocusNode = createOnce(
    () => FocusNode(),
    dispose: (node) => node.dispose(),
  );
  final labelFocusNode = createOnce(
    () => FocusNode(),
    dispose: (node) => node.dispose(),
  );

  @override
  Widget build(BuildContext context) {
    final revision = createOnce(() => ValueNotifier<int>(0));
    watch(revision);

    final subAdministrativeAreaFocusNode = createOnce(
      () => FocusNode(),
      dispose: (node) => node.dispose(),
    );
    final subLocalityFocusNode = createOnce(
      () => FocusNode(),
      dispose: (node) => node.dispose(),
    );
    final poBoxFocusNode = createOnce(
      () => FocusNode(),
      dispose: (node) => node.dispose(),
    );
    final neighborhoodFocusNode = createOnce(
      () => FocusNode(),
      dispose: (node) => node.dispose(),
    );

    callOnce((context) {
      FocusScope.of(context).requestFocus(labelFocusNode);
    });

    final hasSubAdministrativeArea = _address.subAdministrativeArea != null;
    final hasSubLocality = _address.subLocality != null;
    final hasPoBox = _address.poBox != null;
    final hasNeighborhood = _address.neighborhood != null;

    void addField(PopUpItem item) {
      final FocusNode focusNode;
      switch (item) {
        case PopUpItem.addSubAdministrativeArea:
          focusNode = subAdministrativeAreaFocusNode;
          _address.subAdministrativeArea = '';
        case PopUpItem.addSubLocality:
          focusNode = subLocalityFocusNode;
          _address.subLocality = '';
        case PopUpItem.addPoBox:
          focusNode = poBoxFocusNode;
          _address.poBox = '';
        case PopUpItem.addNeighborhood:
          focusNode = neighborhoodFocusNode;
          _address.neighborhood = '';
      }
      revision.value++;
      FocusScope.of(context).requestFocus(focusNode);
    }

    void clearField(void Function() clear) {
      clear();
      revision.value++;
      di<ContactPageManager>().formModified.value = true;
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          FormBuilderTextField(
            key: const Key('address_label'),
            name: '${_namePrefix}_label',
            initialValue: _address.label,
            focusNode: labelFocusNode,
            decoration: InputDecoration(
              labelText: "Label",
              suffix: Focus(
                descendantsAreFocusable: false,
                canRequestFocus: false,
                child: IconButton(
                  tooltip: "Delete this address, if no mail is linked to it",
                  icon: Icon(Icons.delete_forever),
                  onPressed: () {
                    di.get<ContactPageManager>().deleteAddressCommand.run(
                      _address,
                    );
                  },
                ),
              ),
            ),
            onChanged: (value) {
              _address.label = value;
              di<ContactPageManager>().formModified.value = true;
            },
            validator: (value) {
              final labelText = value?.trim() ?? '';
              if (labelText.isEmpty) {
                return 'Label is required';
              }
              final isDuplicate = di<ContactPageManager>().addresses.any(
                (a) =>
                    !identical(a, _address) &&
                    (a.label)?.trim().toLowerCase() == labelText.toLowerCase(),
              );
              return isDuplicate ? 'Labels must be unique' : null;
            },
          ),
          FormBuilderTextField(
            key: const Key('address_street'),
            decoration: const InputDecoration(labelText: "Street"),
            name: '${_namePrefix}_street',
            initialValue: _address.street ?? "",
            onChanged: (value) {
              _address.street = value ?? '';
              di<ContactPageManager>().formModified.value = true;
            },
          ),
          Row(
            children: [
              Expanded(
                child: FormBuilderTextField(
                  key: const Key('address_city'),
                  decoration: const InputDecoration(labelText: "City"),
                  name: '${_namePrefix}_city',
                  initialValue: _address.city ?? "",
                  onChanged: (value) {
                    _address.city = value ?? '';
                    di<ContactPageManager>().formModified.value = true; 
                  },
                ),
              ),
              Expanded(
                child: FormBuilderTextField(
                  key: const Key('address_state'),
                  decoration: const InputDecoration(labelText: "State"),
                  name: '${_namePrefix}_state',
                  initialValue: _address.state ?? "",
                  onChanged: (value) {
                    _address.state = value ?? '';
                    di<ContactPageManager>().formModified.value = true; 
                  },
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: FormBuilderTypeAhead<String>(
                  key: const Key('address_country'),
                  direction: .up,
                  decoration: const InputDecoration(labelText: "Country"),
                  name: '${_namePrefix}_country',
                  initialValue: _address.country != null
                      ? WorldPickerService.fromCountryName(_address.country!)
                            .firstOrNull?.name
                      : null,
                  validator: FormBuilderValidators.country(countryWhitelist: WorldPickerService.countries.map((e) => e.name).toList(), checkNullOrEmpty: false),
                  onSelected: (selection) {
                    _address.country = selection;
                    di<ContactPageManager>().formModified.value = true; 
                    FocusScope.of(context).requestFocus(postalCodeFocusNode); //nextFocus is the focusNode to which you want to give focus. you have to assign this focus node that textField
                  },
                  itemBuilder: (BuildContext context, String value) {
                    final country = WorldPickerService.fromCountryName(value).first;
                    return ListTile(
                      title: Text("${country.name} - ${country.isoCode}"),
                    );
                  },
                  selectionToTextTransformer: (suggestion) => suggestion,
                  suggestionsCallback: (String value) {
                    final countries = WorldPickerService.fromCountryName(value);
                    final foundIsoCode = WorldPickerService.fromIsoCode(value);

                    if (foundIsoCode != null) {
                      countries.add(foundIsoCode);
                    }
                    return countries.map((e) => e.name)
                        .toList();
                  },
                ),
              ),
              Expanded(
                child: FormBuilderTextField(
                  key: const Key('address_postalCode'),
                  decoration: const InputDecoration(labelText: "Postal code"),
                  name: '${_namePrefix}_postalCode',
                  initialValue: _address.postalCode ?? "",
                  focusNode: postalCodeFocusNode,
                  onChanged: (value) {
                    _address.postalCode = value ?? '';
                    di<ContactPageManager>().formModified.value = true;
                  },
                  validator: _address.country != null
                      ? FormBuilderValidators.match(
                          errorText: "Invalid postal code",
                          checkNullOrEmpty: false,
                          RegExp(
                            WorldPickerService.countries
                                    .where(
                                      (element) =>
                                          element.name == _address.country!,
                                    )
                                    .firstOrNull
                                    ?.zipCodePattern ??
                                r'.*',
                          ),
                        )
                      : null,
                ),
              ),
            ],
          ),

          if (hasSubAdministrativeArea)
            FormBuilderTextField(
              key: const Key('address_subAdministrativeArea'),
              name: '${_namePrefix}_subAdministrativeArea',
              initialValue: _address.subAdministrativeArea,
              focusNode: subAdministrativeAreaFocusNode,
              decoration: InputDecoration(
                labelText: "Sub administrative area",
                suffix: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => clearField(() {
                    _address.subAdministrativeArea = null;
                  }),
                ),
              ),
              onChanged: (value) {
                _address.subAdministrativeArea = value ?? '';
                di<ContactPageManager>().formModified.value = true;
              },
            ),
          if (hasSubLocality)
            FormBuilderTextField(
              key: const Key('address_subLocality'),
              name: '${_namePrefix}_subLocality',
              initialValue: _address.subLocality,
              focusNode: subLocalityFocusNode,
              decoration: InputDecoration(
                labelText: "Sub locality",
                suffix: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => clearField(() {
                    _address.subLocality = null;
                  }),
                ),
              ),
              onChanged: (value) {
                _address.subLocality = value ?? '';
                di<ContactPageManager>().formModified.value = true;
              },
            ),
          if (hasPoBox)
            FormBuilderTextField(
              key: const Key('address_poBox'),
              name: '${_namePrefix}_poBox',
              initialValue: _address.poBox,
              focusNode: poBoxFocusNode,
              decoration: InputDecoration(
                labelText: "PO Box",
                suffix: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => clearField(() {
                    _address.poBox = null;
                  }),
                ),
              ),
              onChanged: (value) {
                _address.poBox = value ?? '';
                di<ContactPageManager>().formModified.value = true;
              },
            ),
          if (hasNeighborhood)
            FormBuilderTextField(
              key: const Key('address_neighborhood'),
              name: '${_namePrefix}_neighborhood',
              initialValue: _address.neighborhood,
              focusNode: neighborhoodFocusNode,
              decoration: InputDecoration(
                labelText: "Neighborhood",
                suffix: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => clearField(() {
                    _address.neighborhood = null;
                  }),
                ),
              ),
              onChanged: (value) {
                _address.neighborhood = value ?? '';
                di<ContactPageManager>().formModified.value = true;
              },
            ),

          Row(
            spacing: 16,
            children: [
              Expanded(
                child: FormBuilderCheckbox(
                  key: const Key('address_preferred'),
                  name: '${_namePrefix}_preferred',
                  title: const Text("Preferred address"),
                  initialValue: di<ContactPageManager>().isPreferred(_address),
                  onChanged: (isPreferred) {
                    final current = _address;
                    di<ContactPageManager>().setPreferredAddress(
                      isPreferred == true ? current : null,
                    );
                  },
                ),
              ),
              if (!hasSubAdministrativeArea ||
                  !hasSubLocality ||
                  !hasPoBox ||
                  !hasNeighborhood)
                PopupMenuButton<PopUpItem>(
                  key: const Key('address_addFieldMenu'),
                  onSelected: addField,
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<PopUpItem>>[
                        if (!hasNeighborhood)
                          const PopupMenuItem<PopUpItem>(
                            value: PopUpItem.addNeighborhood,
                            child: Text('Add a neighborhood'),
                          ),
                        if (!hasPoBox)
                          const PopupMenuItem<PopUpItem>(
                            value: PopUpItem.addPoBox,
                            child: Text('Add a po box'),
                          ),
                        if (!hasSubAdministrativeArea)
                          const PopupMenuItem<PopUpItem>(
                            value: PopUpItem.addSubAdministrativeArea,
                            child: Text('Add a sub-administrative area'),
                          ),
                        if (!hasSubLocality)
                          const PopupMenuItem<PopUpItem>(
                            value: PopUpItem.addSubLocality,
                            child: Text('Add a sub-locality'),
                          ),
                      ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
