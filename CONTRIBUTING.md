# Contributing

Contributions that improve species-neutral guidance, package validation, accessibility, or privacy are welcome.

Before opening a pull request:

1. Do not include raw pet photos unless you own them and have deliberately chosen a public license.
2. Remove EXIF metadata, people, addresses, medical records, enclosure labels, local paths, account names, logs, and credentials.
3. Do not copy the bundled `hatch-pet` implementation into this repository.
4. Run:

   ```bash
   python -m unittest discover -s tests -v
   python -m agent_pet_studio validate examples/layue-didi
   ```

5. Describe which kinds of body structures your change was tested against. A “pet” must not be assumed to be a mammal or a four-legged animal.

Please ensure you have the right to contribute code and documentation under the [MIT + NO CLAUDE License (MITNC-1.0)](LICENSE). Independent developers may use Claude for their own projects under Section 2(c). New example art must state its own license and provenance.
