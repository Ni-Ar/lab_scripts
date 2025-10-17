# lab_scripts

Collection of utility scripts for bioinformatics workflows and image processing.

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

## fix_tiff_16bit.sh

Normalizes and converts raw TIFFs from iBright imaging systems into clean 16-bit grayscale, LZW-compressed TIFFs readable by ImageLab. The TIFF files exported by [iBright instruments](https://www.thermofisher.com/es/en/home/life-science/protein-biology/protein-assays-analysis/western-blotting/detect-proteins-western-blot/western-blot-imaging-analysis/ibright-systems.html) are technically valid but **poorly annotated**, they lack key metadata such as photometric interpretation, bit depth description, and color channel definitions. These files cannot be read by other scientific imaging software such as [ImageLab](https://www.bio-rad.com/en-es/product/image-lab-software?ID=KRE6P5E8Z) (Bio-Rad), or command-line tools like [ffmpeg](https://www.ffmpeg.org/).

**Requires**:

-  [tiff2rgba](https://libtiff.gitlab.io/libtiff/tools/tiff2rgba.html#tiff2rgba) ([libtiff](https://libtiff.gitlab.io/libtiff/))
-  [ffmpeg](https://www.ffmpeg.org/)
-  [tiffcp](https://libtiff.gitlab.io/libtiff/tools/tiffcp.html#tiffcp) ([libtiff](https://libtiff.gitlab.io/libtiff/))

### Usage

```bash
./fix_tiff_16bit.sh -i <input.tif> [-o <output.tif>] [-h]
```

**Flags**

- `-i` : **Required.** Path to the input TIFF file
- `-o` : **Optional.** Path to the output TIFF file. Default: same directory appending `_16bitLZW.tif`
- `-h` : Show help/usage

### Example

```bash
./fix_tiff_16bit.sh -i WB_Img1.tif
# produces WB_Img1_16bitLZW.tif (in the same folder)
```

## License

MIT License. See [LICENSE](https://mit-license.org/) for details.