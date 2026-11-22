# 定义一个名为 imgconv 的 fish 函数，合并了原来的 heic2png 和 blogimg
# 用法示例：
#   imgconv -t png *.heic     转成 PNG，保留原图（相当于原来的 heic2png）
#   imgconv -b IMG_1234.HEIC  转成博客用的 WebP 并删除原图（相当于原来的 blogimg）
#   imgconv -t jpg -q 80 a.heic  转成质量 80 的 JPG，不缩放、保留原图
function imgconv --description 'Convert images to another format (-t FORMAT, -q QUALITY, -b for blog-ready output)'

    # argparse 解析选项，解析完后 $argv 里只剩下文件列表：
    #   -t/--to=FORMAT  目标格式，结果放在 $_flag_to 里
    #   -q/--quality=N  压缩质量；! 后面的 _validate_int 是 fish 自带的检查，保证它是 0–100 的整数
    #   -b/--blog       博客模式：缩小尺寸、压缩、去掉元数据，成功后删除原图
    #   -h/--help       显示用法
    # 解析失败（比如传了不认识的选项）时 argparse 会自己报错，这里直接返回
    argparse 't/to=' 'q/quality=!_validate_int --min 0 --max 100' b/blog h/help -- $argv
    or return

    # 加了 -h，或者一个文件都没给，就打印用法
    if set -q _flag_help; or not set -q argv[1]
        echo 'Usage: imgconv [-t FORMAT] [-q QUALITY] [-b] FILE...'
        echo '  -t, --to FORMAT      目标格式（png、webp、jpg……），默认 webp'
        echo '  -q, --quality N      压缩质量 0–100；不写时由 ImageMagick 决定（博客模式为 80）'
        echo '  -b, --blog           长边缩到 1600px、质量 80、去掉 EXIF/GPS，成功后删除原图'
        # return 不带参数时返回上一条命令的状态：-h 时为 0（成功），缺少文件时为 1（失败）
        set -q _flag_help
        return
    end

    # 没有指定 -t 时默认转成 webp；string lower 把 PNG 之类统一成小写扩展名
    set -q _flag_to; or set _flag_to webp
    set -l fmt (string lower -- $_flag_to)

    # 传给 ImageMagick 的处理参数：
    #   -auto-orient              按照片里记录的拍摄方向把图片摆正，所有模式都做
    # 博客模式再追加：
    #   -strip                    删除 EXIF 等元数据（包括 GPS 位置）
    #   -colorspace sRGB          转成网页标准色彩空间 sRGB
    #   -resize '1600x1600>'      长边缩到不超过 1600 像素；'>' 表示只缩小、不放大
    set -l opts -auto-orient
    if set -q _flag_blog
        set -a opts -strip -colorspace sRGB -resize '1600x1600>'
        # 博客模式默认质量 80，-q 可以覆盖
        set -q _flag_quality; or set _flag_quality 80
    end

    #   -quality N                压缩质量（0–100，越高越清晰、文件越大）；对 PNG 这类无损格式表示压缩级别
    if set -q _flag_quality
        set -a opts -quality $_flag_quality
    end

    # 记录是否有文件失败，最后作为函数的退出状态
    set -l failed 0

    for f in $argv
        # 把扩展名换成目标格式，例如 IMG_1234.HEIC → IMG_1234.png
        set -l out (path change-extension $fmt $f)

        # 输出和输入是同一个文件（原图已经是目标格式）就跳过，
        # 避免覆盖原图，博客模式下更会被后面的 rm 删掉。
        # 比较时忽略大小写，因为 macOS 的文件系统里 a.PNG 和 a.png 是同一个文件
        if test (string lower -- $out) = (string lower -- $f)
            echo "跳过 $f：已经是 $fmt" >&2
            set failed 1
            continue
        end

        # 转换失败时 magick 自己会打印错误，原图保留，继续处理下一个
        if not magick $f $opts $out
            set failed 1
            continue
        end

        # 博客模式下，转换成功才删除原图
        if set -q _flag_blog
            rm $f; or set failed 1
        end

        echo "→ $out"
    end

    return $failed

    # 函数定义结束
end
