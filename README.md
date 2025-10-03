# lab_scripts

Collection of utility scripts for bioinformatics workflows.

## make_vst_group_configs.sh

Generates grouping configuration files for `vast-tools merge` from a **head-less** metadata table.

- The metadata file must be tab-delimited, with the **first column containing individual file names** and columns 2 to N containing all possible grouping options.  
- For each unique group in columns 2..N, the script creates a **2-column config file** (file name + group).  
- Files are written to a specified output folder, **numbered in the order the groups first appear** across columns, with **zero-padded numbers** for consistent ordering.  
- Each config file contains only the **file name and group column**, regardless of how many columns the input has.  

### Usage

```bash
./make_vst_group_configs.sh -p <path-to-metadata-file> -o <output-dir> [-h]
```

**Flags**

- `-p` : Path to metadata file (required)
- `-o` : Output directory for section files (required)
- `-h` : Show help/usage

### Example
```bash
./make_vst_group_configs.sh -p example_metadata.tab -o config_groups
```

## License

MIT License. See [LICENSE](https://mit-license.org/) for details.